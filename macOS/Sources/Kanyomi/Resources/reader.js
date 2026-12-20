(() => {
  if (window.sr) return;
  const send = (type, data = {}) => window.webkit.messageHandlers.reader.postMessage({type, ...data});
  const ignored = 'rt,rp,script,style,head,noscript,[aria-hidden="true"]';
  const clean = text => text.replace(/\s/g, '');
  let nodes = [], total = 0, restoring = false, lastUser = 0, positionTimer, restoreTimer, readerPadding = 64;
  function index() {
    nodes = []; total = 0;
    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, {acceptNode: n => n.parentElement?.closest(ignored) || !clean(n.data) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT});
    while (walker.nextNode()) { const n = walker.currentNode; nodes.push({node:n, start:total, length:clean(n.data).length}); total += clean(n.data).length; }
  }
  function rawOffset(text, target) { let count = 0; for (let i=0; i<text.length; i++) { if (!/\s/.test(text[i])) { if (count === target) return i; count++; } } return text.length; }
  const textBlocks = 'p,li,h1,h2,h3,h4,h5,h6,td,th,blockquote,figcaption,div,section,article,body';
  let autoFurigana = false, furiganaRequest = 0, furiganaBlocks = [], furiganaChapter = '';
  function removeAutoFurigana() {
    document.querySelectorAll('ruby[data-sr-auto-ruby]').forEach(ruby=>{
      ruby.querySelectorAll('rt,rp').forEach(el=>el.remove());
      ruby.replaceWith(...ruby.childNodes);
    });
    document.body.normalize();
    index();
  }
  function requestFurigana(enabled,force=false) {
    if (enabled===autoFurigana && !force) return;
    autoFurigana=enabled;
    const request=++furiganaRequest;
    const anchor=visibleOffset();
    removeAutoFurigana();
    paintLookup();
    furiganaBlocks=[];
    if (!enabled) { scrollToOffset(anchor); return; }
    const blocks=new Map();
    for (const {node} of nodes) {
      if (node.parentElement.closest('svg,math,pre,code')) continue;
      const element=node.parentElement.closest(textBlocks) || node.parentElement;
      if (!blocks.has(element)) blocks.set(element,{id:blocks.size,text:'',parts:[],language:''});
      const block=blocks.get(element);
      block.parts.push({node,start:block.text.length,length:node.length});
      block.text+=node.data;
    }
    for (const [element,block] of blocks) {
      for (let el=element;el;el=el.parentElement) {
        const language=el.getAttribute('lang') || el.getAttribute('xml:lang');
        if (language) { block.language=language; break; }
      }
      furiganaBlocks.push(block);
    }
    send('furigana',{chapter:furiganaChapter,request,blocks:furiganaBlocks.map(({id,text,language})=>({id,text,language}))});
  }
  function applyFurigana(request,annotations,chapter=furiganaChapter) {
    if (!autoFurigana || request!==furiganaRequest || chapter!==furiganaChapter) return;
    const anchor=visibleOffset();
    restoring=true;
    for (const annotation of annotations) {
      const block=furiganaBlocks[annotation.id];
      if (!block) continue;
      for (const item of [...annotation.readings].sort((a,b)=>b.offset-a.offset)) {
        const end=item.offset+item.length;
        const parts=block.parts.filter(p=>p.start<end && p.start+p.length>item.offset);
        // Keep publisher ruby authoritative and avoid partial-element rewrites.
        if (!parts.length || parts.some(p=>!p.node.isConnected || p.node.parentElement.closest('ruby'))) continue;
        const first=parts[0],last=parts[parts.length-1],range=document.createRange();
        try {
          range.setStart(first.node,item.offset-first.start);
          range.setEnd(last.node,end-last.start);
          if (range.toString()!==item.text) continue;
          const ruby=document.createElement('ruby');ruby.setAttribute('data-sr-auto-ruby','');
          range.surroundContents(ruby);
          const reading=document.createElement('rt');reading.textContent=item.reading;ruby.append(reading);
        } catch { /* Skip tokens crossing partially selected publisher elements. */ }
      }
    }
    furiganaBlocks=[];
    index();lastLookup=-1;paintLookup();scrollToOffset(anchor);
    finishRestoring(180);
  }
  function selectionBaseText(range) {
    const fragment=range.cloneContents();
    fragment.querySelectorAll(ignored).forEach(el=>el.remove());
    return fragment.textContent;
  }
  function paragraphFonts(fallbacks, font) {
    document.querySelectorAll('[data-sr-font]').forEach(el=>el.removeAttribute('data-sr-font'));
    if (!fallbacks.length) return '';
    const blocks = new Map();
    for (const {node} of nodes) {
      const block = node.parentElement.closest(textBlocks) || node.parentElement;
      blocks.set(block, (blocks.get(block) || '') + node.data);
    }
    const plans = fallbacks.map(f=>({...f,missing:new Set(f.missing),supported:new Set(f.supported)}));
    const primary = [];
    for (const [block,text] of blocks) {
      const han = [...text].filter(c=>/\p{Script=Han}/u.test(c));
      const choice = plans.findIndex(f=>han.some(c=>f.missing.has(c)) && han.every(c=>f.supported.has(c)));
      if (choice >= 0) block.setAttribute('data-sr-font', String(choice));
      else primary.push(block);
    }
    // A container's fallback must not spill into independent Japanese paragraphs.
    // Leave unrelated publisher styles and every original text node intact.
    for (const block of primary) if (block.parentElement?.closest('[data-sr-font]')) block.setAttribute('data-sr-font','-1');
    return '[data-sr-font],[data-sr-font] :is(span,ruby,rb,rt,rp,a,em,strong,b,i,small,mark){font-family:var(--sr-paragraph-font)!important}' + [{font},...fallbacks].map((f,i)=>{
      const selector = `[data-sr-font="${i-1}"]`;
      const families = [...new Set([f.font,font])].map(name=>JSON.stringify(name)).join(',');
      return `${selector}{--sr-paragraph-font:${families},serif}`;
    }).join('');
  }
  function offsetOf(node, raw) { const entry = nodes.find(e=>e.node===node); return entry ? entry.start + clean(node.data.slice(0,raw)).length : 0; }
  function rangesAt(offset, length=1) {
    const end=offset+length, ranges=[];
    for(const e of nodes) {
      if(e.start>=end)break;
      if(e.start+e.length<=offset)continue;
      const r=document.createRange();
      r.setStart(e.node,rawOffset(e.node.data,Math.max(0,offset-e.start)));
      r.setEnd(e.node,rawOffset(e.node.data,Math.min(e.length,end-e.start)-1)+1);
      ranges.push(r);
    }
    return ranges;
  }
  function rangeAt(offset,length=1) {
    const ranges=rangesAt(offset,length);if(!ranges.length)return null;
    const r=ranges[0].cloneRange(),last=ranges[ranges.length-1];r.setEnd(last.endContainer,last.endOffset);return r;
  }
  let lookupMark=null, lastLookup=-1;
  function paintLookup() {
    document.querySelectorAll('.sr-lookup-overlay').forEach(el=>el.remove());
    const ranges=lookupMark?rangesAt(lookupMark.offset,lookupMark.length):[];
    if(window.CSS?.highlights && window.Highlight) {
      CSS.highlights.set('sr-lookup',new Highlight(...ranges));return;
    }
    for(const r of ranges)for(const rect of r.getClientRects()) {
      const el=document.createElement('div');el.className='sr-lookup-overlay';el.setAttribute('aria-hidden','true');
      el.style.cssText=`position:fixed;pointer-events:none;z-index:2147483647;background:#c77c5c55;left:${rect.left}px;top:${rect.top}px;width:${rect.width}px;height:${rect.height}px`;
      document.body.append(el);
    }
  }
  function lookupHighlight(offset,length) {lookupMark=length>0?{offset,length}:null;paintLookup()}
  function scrollToOffset(offset) {
    const r=rangeAt(offset); if (!r) return;
    const rect=r.getBoundingClientRect(); const vertical=getComputedStyle(document.body).writingMode.startsWith('vertical');
    if (vertical) window.scrollBy({left:rect.right-innerWidth+readerPadding, behavior:'instant'});
    else window.scrollBy({top:rect.top-readerPadding, behavior:'instant'});
  }
  function visibleOffset() {
    const vertical=getComputedStyle(document.body).writingMode.startsWith('vertical');
    // Probe the first visible line; fall back to text range rectangles for illustrated pages.
    const edge=readerPadding+4;
    const xs=vertical ? [innerWidth-edge,innerWidth-edge-32,innerWidth-edge-72,innerWidth/2] : [readerPadding,readerPadding+32,readerPadding+76,innerWidth/2];
    for (const x of xs) for (const y of [edge,edge+32,edge+72,edge+132,innerHeight/2]) {
      const r=document.caretRangeFromPoint(x,y); if (r && nodes.some(e=>e.node===r.startContainer)) return offsetOf(r.startContainer,r.startOffset);
    }
    for (const e of nodes) { const r=document.createRange(); r.selectNodeContents(e.node); const box=r.getBoundingClientRect(); if (box.bottom>0 && box.top<innerHeight && box.right>0 && box.left<innerWidth) return e.start; }
    return total;
  }
  function position() { if(restoring) return; send('position',{offset:visibleOffset(),count:total,reading:Date.now()-lastUser<1500}); }
  function finishRestoring(delay) {
    clearTimeout(restoreTimer);
    restoreTimer = setTimeout(() => {
      restoring = false;
      position();
    }, delay);
  }

  function sentenceAt(node, raw) {
    const block=node.parentElement.closest('p,li,div,section') || node.parentElement;
    const text=[...block.childNodes].length ? (()=>{ const w=document.createTreeWalker(block,NodeFilter.SHOW_TEXT,{acceptNode:n=>n.parentElement?.closest(ignored)?NodeFilter.FILTER_REJECT:NodeFilter.FILTER_ACCEPT});let all='',point=0;while(w.nextNode()){if(w.currentNode===node)point=all.length+raw;all+=w.currentNode.data}return {all,point};})() : {all:node.data,point:raw};
    let start=text.point, end=text.point;
    while(start>0 && !/[。！？!?\n]/.test(text.all[start-1]))start--;
    while(end<text.all.length && !/[。！？!?\n]/.test(text.all[end]))end++;
    if(end<text.all.length)end++;
    return text.all.slice(start,end).trim();
  }
  let hover, hoverFrame;
  const segmenter=new Intl.Segmenter('ja',{granularity:'grapheme'}), glyphCache=new WeakMap();
  function adjacentGlyphs(node,raw) {
    let cached=glyphCache.get(node);
    if(!cached || cached.text!==node.data){cached={text:node.data,parts:[...segmenter.segment(node.data)]};glyphCache.set(node,cached)}
    const parts=cached.parts;let low=0,high=parts.length;
    while(low<high){const mid=(low+high)>>1;if(parts[mid].index<raw)low=mid+1;else high=mid}
    return parts.slice(Math.max(0,low-1),Math.min(parts.length,low+1));
  }
  function glyphAt(x,y) {
    const caret=document.caretRangeFromPoint(x,y);
    if(!caret || caret.startContainer.nodeType!==Node.TEXT_NODE)return null;
    const entryIndex=nodes.findIndex(e=>e.node===caret.startContainer);
    if(entryIndex<0)return null;
    // Carets represent insertion positions, so test both adjacent glyphs, including
    // a neighboring text node at a ruby/span boundary. Never accept a nearest glyph.
    for(const e of nodes.slice(Math.max(0,entryIndex-1),entryIndex+2)) {
      for(const part of adjacentGlyphs(e.node,e.node===caret.startContainer?caret.startOffset:e.start<nodes[entryIndex].start?e.node.data.length:0)) {
        if(/\s/.test(part.segment))continue;
        const r=document.createRange();r.setStart(e.node,part.index);r.setEnd(e.node,part.index+part.segment.length);
        if([...r.getClientRects()].some(b=>x>=b.left && x<b.right && y>=b.top && y<b.bottom))return {node:e.node,raw:part.index,length:part.segment.length};
      }
    }
    return null;
  }
  function lookupAt(x,y,selected=false) {
    const selection=window.getSelection(),hasSelection=selected && selection?.rangeCount && !selection.isCollapsed;
    const selectedRange=hasSelection?selection.getRangeAt(0):null;
    const selectedText=hasSelection?clean(selectionBaseText(selectedRange)):'';
    const hit=hasSelection?{node:selectedRange.startContainer,raw:selectedRange.startOffset,length:selectedText.length}:glyphAt(x,y);
    if(!hit || hit.node.nodeType!==Node.TEXT_NODE || hit.node.parentElement.closest(ignored))return;
    const {node,raw}=hit,offset=offsetOf(node,raw);
    if(!selected && offset===lastLookup)return;
    const block=node.parentElement.closest('p,li,div,section') || node.parentElement;
    let text=selectedText;
    if(!hasSelection) {
      const startIndex=nodes.findIndex(e=>e.node===node);
      for(const e of nodes.slice(startIndex)) {
        if((e.node.parentElement.closest('p,li,div,section')||e.node.parentElement)!==block)break;
        text+=clean(e.node.data.slice(e.node===node?raw:0));
        if(text.length>=(window.sr.scanLength||24)*2)break;
      }
      text=[...text].slice(0,window.sr.scanLength||24).join('');
    }
    if(!text)return;
    lastLookup=offset;lookupHighlight(offset,hit.length);
    send('lookup',{text,sentence:sentenceAt(node,raw),offset,x,y});
  }
  document.addEventListener('mouseup', e=>{if(!window.sr.tapLookup || e.button!==0 || e.target.closest('a'))return;lastUser=Date.now();lookupAt(e.clientX,e.clientY,true)});
  document.addEventListener('mousemove', e=>{hover={x:e.clientX,y:e.clientY};if(e.shiftKey && !window.getSelection()?.toString() && !hoverFrame){const scan=()=>{hoverFrame=null;lookupAt(hover.x,hover.y)};hoverFrame=document.visibilityState==='hidden'?setTimeout(scan,0):requestAnimationFrame(scan)}});
  document.addEventListener('keydown', e=>{lastUser=Date.now();send('activity');if(e.key==='Shift'&&hover)lookupAt(hover.x,hover.y);if(e.key==='ArrowRight'||e.key==='ArrowLeft'||e.key===' '){if(!window.getSelection()?.toString()){e.preventDefault();window.sr.page(e.key==='ArrowLeft'?-1:1)}}});
  document.addEventListener('wheel',()=>{lastUser=Date.now();send('activity')},{passive:true});
  document.addEventListener('click',e=>{const a=e.target.closest('a');if(a){e.preventDefault();send('link',{href:a.href})}},true);
  window.addEventListener('resize',paintLookup);
  window.addEventListener('scroll',()=>{paintLookup();clearTimeout(positionTimer);positionTimer=setTimeout(position,160)},{passive:true});
  window.sr={
    scanLength:24,
    tapLookup:true,
    configure(p){
      restoring=true;
      let style=document.getElementById('sr-style');if(!style){style=document.createElement('style');style.id='sr-style';document.head.append(style)}
      const font=JSON.stringify(p.font);
      readerPadding=p.padding ?? 64;
      const margins=readerPadding*2;
      window.sr.tapLookup=p.tapLookup!==false;
      const fontCSS=paragraphFonts(p.fontFallbacks || [],p.font);
      // Image-only XHTML often uses a 100% SVG inside fixed-size publisher wrappers.
      // Give it a viewport-sized horizontal canvas independent of text preferences.
      const content=document.body.cloneNode(true);
      content.querySelectorAll(`${ignored},svg`).forEach(el=>el.remove());
      const illustration=!clean(content.textContent) && document.body.querySelectorAll('img,svg').length===1;
      document.body.classList.toggle('sr-illustration',illustration);
      const layout = p.vertical
        ? `height:calc(100vh - ${margins}px);min-width:calc(100vw - ${margins}px);`
        : `max-width:860px;margin-inline:auto!important;min-height:calc(100vh - ${margins}px);`;
      style.textContent = `
        html, body {
          background:${p.background}!important;
          color:${p.foreground}!important;
        }
        body {
          writing-mode:${p.vertical ? 'vertical-rl' : 'horizontal-tb'}!important;
          font-family:${font},serif!important;
          font-size:${p.fontSize}px!important;
          line-height:${p.lineHeight}!important;
          margin:0!important;
          padding:${readerPadding}px!important;
          box-sizing:content-box;
          ${layout}
        }
        p, div, span, li { font-size:inherit; }
        img, svg {
          max-width:min(100%,calc(100vw - ${margins}px));
          max-height:calc(100vh - ${margins}px);
          object-fit:contain;
        }
        body.sr-illustration {
          writing-mode:horizontal-tb!important;
          display:flex!important;
          align-items:center;
          justify-content:center;
          width:100%!important;
          max-width:none!important;
          min-width:0!important;
          height:100vh!important;
          min-height:0!important;
          margin:0!important;
          padding:24px!important;
          box-sizing:border-box!important;
          overflow:hidden;
        }
        body.sr-illustration :is(div,p,section,figure,a) { display:contents!important; }
        body.sr-illustration :is(img,svg) {
          display:block!important;
          width:100%!important;
          height:100%!important;
          max-width:100%!important;
          max-height:100%!important;
          object-fit:contain!important;
        }
        ruby[data-sr-auto-ruby] { ruby-position:over;ruby-align:center; }
        ruby[data-sr-auto-ruby]>rt { font-size:.5em;line-height:1.2;font-weight:normal; }
        rt { ${p.showRuby ? '' : 'visibility:hidden;'} }
        ::selection { background:#c77c5c66; }
        a { color:inherit; }
        ::highlight(sr-lookup) { background:#c77c5c88;color:inherit; }
        mark.sr-highlight { background:#c77c5c70;color:inherit; }
        ${fontCSS}
        ${p.customCSS || ''}
      `;
      window.sr.scanLength=p.scanLength;finishRestoring(180);
      furiganaChapter=p.chapterKey || '';
      requestFurigana(p.autoFurigana===true && p.showRuby!==false);
    },
    restore(offset, fragment) {
      restoring = true;
      if (fragment) document.getElementById(fragment)?.scrollIntoView();
      else if (document.body.classList.contains('sr-illustration')) window.scrollTo(0, 0);
      else scrollToOffset(offset);
      finishRestoring(300);
    },
    page(direction){lastUser=Date.now();const vertical=getComputedStyle(document.body).writingMode.startsWith('vertical');window.scrollBy({left:vertical?-direction*(innerWidth-96):0,top:vertical?0:direction*(innerHeight-96),behavior:'smooth'})},
    lookupHighlight,
    applyFurigana,
    highlight(offset,length){const r=rangeAt(offset,length);if(r){const selection=window.getSelection();selection.removeAllRanges();selection.addRange(r)}},
    marks(passages){if(autoFurigana)removeAutoFurigana();document.querySelectorAll('mark.sr-highlight').forEach(el=>el.replaceWith(...el.childNodes));index();for(const p of [...passages].sort((a,b)=>b.offset-a.offset)){const r=rangeAt(p.offset,p.text.length);if(r){const mark=document.createElement('mark');mark.className='sr-highlight';try{r.surroundContents(mark)}catch{}}}index();paintLookup();if(autoFurigana)requestFurigana(true,true)}
  };
  function ready(){index();send('ready',{count:total})}
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',ready);else ready();
})();

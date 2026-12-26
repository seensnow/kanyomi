import { useEffect, useState } from 'react'

type BookCoverProps = {
  title: string
  cover?: Blob
}

function BookCover(props: BookCoverProps) {
  const [coverUrl, setCoverUrl] = useState('')

  useEffect(() => {
    if (!props.cover) {
      return
    }

    const reader = new FileReader()

    reader.onload = () => {
      if (typeof reader.result === 'string') {
        setCoverUrl(reader.result)
      }
    }

    reader.readAsDataURL(props.cover)

    return () => reader.abort()
  }, [props.cover])

  if (coverUrl) {
    return <img className="book-cover-image" src={coverUrl} alt="" />
  }

  const vertical = /^[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]{1,5}$/u.test(props.title)
  const cloth = new TextEncoder().encode(props.title).reduce((sum, byte) => (sum + byte) % 3, 0)
  return (
    <span className={`cloth-cover cloth-${cloth}`}>
      <span className={vertical ? 'title-slip' : 'cover-title'}>{props.title}</span>
    </span>
  )
}

export default BookCover

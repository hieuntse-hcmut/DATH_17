import { useEffect, useRef, useState } from 'react'
import { getYouTubeId, loadYouTubeApi, type YTPlayer, type YTPlayerEvent } from '../services/youtube'

const DONE_RATIO = 0.9 // xem đủ 90% thì tính là xong
const SEEK_TOLERANCE = 2 // giây: sai số cho phép khi so với vị trí xa nhất
const TICK_MS = 250
const EMIT_EVERY_MS = 5000

export interface VideoProgress {
  position: number // vị trí đang xem (giây)
  furthest: number // vị trí xa nhất đã xem hợp lệ (giây)
  duration: number // tổng thời lượng (giây)
  percent: number // 0..1, theo furthest
}

interface Props {
  videoUrl?: string
  title: string
  startAt?: number // giây, để xem tiếp từ chỗ đã dừng
  onOpenToc: () => void
  onProgress?: (p: VideoProgress) => void
  onDone?: () => void // gọi một lần khi xem đủ 90%
}

export default function VideoPlayer({
  videoUrl,
  title,
  startAt = 0,
  onProgress,
  onDone,
}: Readonly<Props>) {
  const id = getYouTubeId(videoUrl)
  const [watchedSeconds, setWatchedSeconds] = useState(0)
  const [durationSeconds, setDurationSeconds] = useState(0)
  const [playerError, setPlayerError] = useState('')

  const hostRef = useRef<HTMLDivElement>(null)
  const startAtRef = useRef(startAt)
  const onProgressRef = useRef(onProgress)
  const onDoneRef = useRef(onDone)
  useEffect(() => {
    onProgressRef.current = onProgress
    onDoneRef.current = onDone
  }, [onProgress, onDone])

  useEffect(() => {
    if (!id || !hostRef.current) return

    let disposed = false
    let timer: number | undefined
    let player: YTPlayer | undefined
    let mount: HTMLDivElement | undefined
    let furthest = startAtRef.current
    let lastEmit = 0
    let lastTickAt = Date.now()
    let doneFired = false
    let playing = false

    const ready = () => !!player && typeof player.getCurrentTime === 'function'

    const emit = () => {
      if (!player || !ready()) return
      const total = player.getDuration() || 0
      if (!disposed) {
        setWatchedSeconds(furthest)
        setDurationSeconds(total)
      }
      onProgressRef.current?.({
        position: player.getCurrentTime(),
        furthest,
        duration: total,
        percent: total ? furthest / total : 0,
      })
    }

    const tick = () => {
      if (!player || !ready()) return
      const now = Date.now()
      const elapsed = (now - lastTickAt) / 1000
      lastTickAt = now

      if (!playing) return

      const time = player.getCurrentTime()
      const total = player.getDuration() || 0
      const rate = player.getPlaybackRate?.() || 1

      // Phát bình thường (kể cả tốc độ 2x, tab bị trình duyệt làm chậm timer)
      // chỉ tiến được khoảng elapsed * rate. Nhảy xa hơn thế = tua tới trước.
      const allowed = furthest + SEEK_TOLERANCE + elapsed * rate
      if (time > allowed) {
        player.seekTo(furthest, true)
        return
      }

      furthest = Math.max(furthest, time)

      if (now - lastEmit > EMIT_EVERY_MS) {
        lastEmit = now
        emit()
      }

      if (!doneFired && total && furthest / total >= DONE_RATIO) {
        doneFired = true
        emit()
        onDoneRef.current?.()
      }
    }

    loadYouTubeApi().then(() => {
      if (disposed || !hostRef.current || !window.YT) return

      // YouTube thay phần tử được truyền vào bằng iframe, nên tạo node riêng để dọn dẹp dễ
      mount = document.createElement('div')
      hostRef.current.appendChild(mount)

      player = new window.YT.Player(mount, {
        videoId: id,
        playerVars: {
          controls: 1, // giữ thanh điều khiển gốc: tốc độ, chất lượng, toàn màn hình...
          fs: 1,
          rel: 0,
          modestbranding: 1,
          playsinline: 1,
          start: Math.floor(startAtRef.current),
          origin: window.location.origin,
        },
        events: {
          onReady: () => {
            lastTickAt = Date.now()
            emit()
          },
          onStateChange: (e: YTPlayerEvent) => {
            // Track only while playing; pause/buffer events do not count watched seconds.
            if (playing && e.data !== 1) tick()
            playing = e.data === 1
            lastTickAt = Date.now()
            if (e.data !== 1) emit()
          },
        },
      })
      lastTickAt = Date.now()
      timer = window.setInterval(tick, TICK_MS)
    }).catch((error: unknown) => {
      if (!disposed) setPlayerError("Không thể khởi tạo theo dõi video. Hãy tải lại trang.")
      console.error("YouTube player initialization failed", error)
    })

    return () => {
      disposed = true
      window.clearInterval(timer)
      if (playing) tick()
      emit() // lưu vị trí cuối trước khi rời bài
      player?.destroy()
      mount?.remove()
    }
  }, [id])

  return (
    <div>
      <div className="relative aspect-video w-full overflow-hidden bg-black">
        {id && (
          <div
            ref={hostRef}
            title={title}
            className="absolute inset-0 [&_iframe]:h-full [&_iframe]:w-full"
          />
        )}
      </div>
      {id && (
        <div className="space-y-2 bg-surface px-4 py-3 text-sm text-fg-muted">
          <div className="flex items-center justify-between gap-2">
            <span>Tiến độ xem video</span>
            <span>
              {durationSeconds > 0
                ? `${Math.min(100, Math.round(watchedSeconds / durationSeconds * 100))}% · ${Math.floor(watchedSeconds)} / ${Math.ceil(durationSeconds)} giây`
                : 'Đang đọc thời lượng...'}
            </span>
          </div>
          <div className="h-1.5 overflow-hidden rounded-full bg-border">
            <div
              className="h-full rounded-full bg-primary transition-all"
              style={{ width: `${durationSeconds > 0 ? Math.min(100, watchedSeconds / durationSeconds * 100) : 0}%` }}
            />
          </div>
          <p className="text-xs">Xem ít nhất 90% để hoàn thành. Tiến độ được gửi lên hệ thống khi đang phát.</p>
          {playerError && <p role="alert" className="text-xs text-red-500">{playerError}</p>}
        </div>
      )}
    </div>
  )
}
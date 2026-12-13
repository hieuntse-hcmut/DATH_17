import { useQuery } from "@tanstack/react-query";
import { Link } from "react-router";
import { getApi } from "~/config/axiosClient";

type Grade = { courseId: number; courseTitle: string; assessmentId: number; assessmentTitle: string; attemptNumber: number; score: number; totalPoints: number; submittedAt: string };
type Schedule = { courseId: number; courseTitle: string; assessmentId: number; assessmentTitle: string; startTime: string; endTime: string | null; durationMinutes: number | null };

export function GradesPage() {
  const query = useQuery({ queryKey: ["my-grades"], queryFn: () => getApi<Grade[]>("/me/grades") });
  return <Records title="Bảng điểm chi tiết" loading={query.isLoading} error={query.isError} empty="Chưa có bài kiểm tra đã chấm điểm.">
    <table className="w-full text-left text-sm"><thead><tr><th>Khóa học</th><th>Bài kiểm tra</th><th>Lần</th><th>Điểm</th><th>Nộp lúc</th></tr></thead><tbody>{query.data?.map((x) => <tr key={`${x.assessmentId}-${x.attemptNumber}`} className="border-t border-border"><td>{x.courseTitle}</td><td>{x.assessmentTitle}</td><td>{x.attemptNumber}</td><td>{x.score}/{x.totalPoints}</td><td>{new Date(x.submittedAt).toLocaleString()}</td></tr>)}</tbody></table>
  </Records>;
}

export function SchedulePage() {
  const query = useQuery({ queryKey: ["my-schedule"], queryFn: () => getApi<Schedule[]>("/me/schedule") });
  return <Records title="Lịch học & thi" loading={query.isLoading} error={query.isError} empty="Chưa có lịch thi được công bố.">
    <ul className="space-y-3">{query.data?.map((x) => <li key={x.assessmentId} className="rounded-xl border border-border p-4"><b>{x.assessmentTitle}</b><p>{x.courseTitle}</p><p>{new Date(x.startTime).toLocaleString()} {x.endTime && `– ${new Date(x.endTime).toLocaleString()}`}</p></li>)}</ul>
  </Records>;
}

function Records({ title, loading, error, empty, children }: { title: string; loading: boolean; error: boolean; empty: string; children: React.ReactNode }) {
  return <main className="mx-auto max-w-5xl space-y-5 px-4 py-8"><Link to="/dashboard" className="text-link">← Trang chủ</Link><h1 className="text-2xl font-bold">{title}</h1>{loading ? <p>Đang tải...</p> : error ? <p className="text-danger">Không thể tải dữ liệu.</p> : <section className="overflow-x-auto rounded-2xl border border-border bg-surface p-5">{children}<p className="sr-only">{empty}</p></section>}</main>;
}

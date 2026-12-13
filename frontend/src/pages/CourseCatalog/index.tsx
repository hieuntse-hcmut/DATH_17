import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Link } from "react-router";
import { getApi, postApi } from "~/config/axiosClient";
import { getErrorMessage } from "~/utils/getErrorMessage";

type Course = { id: number; title: string; description: string | null; enrollmentOpen: boolean };
type MyCourse = { courseId: number };

export default function CourseCatalog() {
  const queryClient = useQueryClient();
  const courses = useQuery({ queryKey: ["course-catalog"], queryFn: () => getApi<Course[]>("/courses"), refetchOnMount: "always", refetchOnWindowFocus: "always" });
  const mine = useQuery({ queryKey: ["my-courses"], queryFn: () => getApi<MyCourse[]>("/courses/me"), refetchOnMount: "always", refetchOnWindowFocus: "always" });
  const enroll = useMutation({
    mutationFn: (id: number) => postApi(`/courses/${id}/enroll`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["my-courses"] }),
  });
  const enrolledIds = new Set((mine.data ?? []).map((course) => course.courseId));

  return <main className="mx-auto max-w-6xl space-y-6 px-4 py-8"><Link to="/my-courses" className="text-link">← Khóa học của tôi</Link><div><h1 className="text-2xl font-bold">Danh mục khóa học</h1><p className="text-fg-muted">Đăng ký các khóa học đang mở.</p></div>{courses.isLoading ? <p>Đang tải...</p> : courses.isError ? <p className="text-danger">Không tải được danh mục.</p> : <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">{courses.data?.map((course) => <article key={course.id} className="rounded-2xl border border-border bg-surface p-5"><h2 className="font-bold">{course.title}</h2><p className="mt-2 min-h-10 text-sm text-fg-muted">{course.description ?? "Chưa có mô tả."}</p><button type="button" disabled={enrolledIds.has(course.id) || !course.enrollmentOpen || enroll.isPending} onClick={() => enroll.mutate(course.id)} className="mt-4 rounded-xl bg-primary px-4 py-2 text-sm font-semibold text-on-primary disabled:opacity-50">{enrolledIds.has(course.id) ? "Đã đăng ký" : course.enrollmentOpen ? "Đăng ký" : "Đã đóng đăng ký"}</button>{enroll.isError && enroll.variables === course.id && <p className="mt-2 text-xs text-danger">{getErrorMessage(enroll.error, "Không thể đăng ký.")}</p>}</article>)}</section>}</main>;
}

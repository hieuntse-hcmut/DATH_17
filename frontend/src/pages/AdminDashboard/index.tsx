import { Link } from "react-router";
import { useQuery } from "@tanstack/react-query";
import { getApi } from "~/config/axiosClient";

type UserStatistics = {
  totalUsers: number;
  activeUsers: number;
  students: number;
  lecturers: number;
  administrators: number;
};

type Course = { id: number; publicationState: "DRAFT" | "PENDING_REVIEW" | "PUBLISHED" | "ARCHIVED"; enrollmentOpen: boolean };

export default function AdminDashboard() {
  const users = useQuery({ queryKey: ["admin-user-statistics"], queryFn: () => getApi<UserStatistics>("/admin/users/statistics") });
  const courses = useQuery({ queryKey: ["admin-courses"], queryFn: () => getApi<Course[]>("/courses") });
  const courseList = courses.data ?? [];
  const cards = [
    ["Sinh viên", users.data?.students],
    ["Giảng viên", users.data?.lecturers],
    ["Tài khoản hoạt động", users.data?.activeUsers],
    ["Khóa học toàn hệ thống", courseList.length],
    ["Khóa học công khai", courseList.filter((course) => course.publicationState === "PUBLISHED").length],
    ["Đợt đăng ký đang mở", courseList.filter((course) => course.enrollmentOpen).length],
  ] as const;

  return (
    <main className="mx-auto max-w-6xl space-y-6 px-4 py-6">
      <header>
        <p className="text-sm font-semibold text-primary">QUẢN TRỊ HỆ THỐNG</p>
        <h1 className="mt-1 text-3xl font-bold text-fg">Tổng quan vận hành</h1>
        <p className="mt-2 text-sm text-fg-muted">Giám sát tài khoản, giảng viên, sinh viên và trạng thái khóa học.</p>
      </header>
      {(users.isError || courses.isError) && <p role="alert" className="text-danger">Không tải được một phần số liệu. Hãy thử lại.</p>}
      <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {cards.map(([label, value]) => (
          <article key={label} className="rounded-2xl border border-border bg-surface p-5 shadow-sm">
            <p className="text-sm text-fg-muted">{label}</p>
            <p className="mt-2 text-3xl font-bold text-fg">{users.isLoading || courses.isLoading ? "…" : value}</p>
          </article>
        ))}
      </section>
      <section className="grid gap-4 md:grid-cols-2">
        <Link to="/admin/users" className="rounded-2xl border border-border bg-surface p-5 font-semibold text-link hover:bg-surface-muted">Quản lý tài khoản và vai trò →</Link>
        <Link to="/admin/courses" className="rounded-2xl border border-border bg-surface p-5 font-semibold text-link hover:bg-surface-muted">Giám sát trạng thái khóa học →</Link>
      </section>
    </main>
  );
}

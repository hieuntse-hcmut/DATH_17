import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState, type FormEvent } from "react";
import { Link, useParams } from "react-router";
import { getApi, postApi } from "~/config/axiosClient";
import { useToast } from "~/components/Toast";
import { useMe } from "~/services/me.query";
import { getErrorMessage } from "~/utils/getErrorMessage";

type EnrollmentStatus = "ACTIVE" | "WITHDRAWN" | "REMOVED";
type RosterEntry = {
  enrollmentId: number;
  studentId: number;
  username: string;
  fullName: string;
  email: string;
  accountStatus: string;
  status: EnrollmentStatus;
  enrolledAt: string;
  statusChangedAt: string;
};

const formatDate = (value: string) => new Intl.DateTimeFormat("vi-VN", {
  dateStyle: "medium", timeStyle: "short",
}).format(new Date(value));

export default function CourseRoster() {
  const { courseId: rawCourseId } = useParams();
  const courseId = Number(rawCourseId);
  const queryClient = useQueryClient();
  const toast = useToast();
  const { data: me } = useMe();
  const [studentId, setStudentId] = useState("");
  const [reason, setReason] = useState("");
  const [includeInactive, setIncludeInactive] = useState(false);
  const [adminOverride, setAdminOverride] = useState(false);

  const roster = useQuery({
    queryKey: ["course-roster", courseId, includeInactive],
    enabled: Number.isInteger(courseId) && courseId > 0,
    queryFn: () => getApi<RosterEntry[]>(`/courses/${courseId}/enrollments`, { includeInactive }),
  });
  const refresh = () => queryClient.invalidateQueries({ queryKey: ["course-roster", courseId] });

  const addStudent = useMutation({
    mutationFn: () => postApi(`/courses/${courseId}/enrollments`, {
      studentId: Number(studentId),
      adminOverride: me?.role === "ADMIN" && adminOverride,
      reason: reason.trim() || undefined,
    }),
    onSuccess: () => {
      setStudentId("");
      setReason("");
      setAdminOverride(false);
      void refresh();
      toast.success("Đã thêm sinh viên vào lớp.");
    },
  });
  const removeStudent = useMutation({
    mutationFn: ({ id, removeReason }: { id: number; removeReason?: string }) =>
      postApi(`/courses/${courseId}/enrollments/${id}/remove`, { reason: removeReason || undefined }),
    onSuccess: () => {
      void refresh();
      toast.success("Đã xóa sinh viên khỏi lớp.");
    },
  });

  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (!/^\d+$/.test(studentId) || Number(studentId) <= 0) {
      toast.error("Nhập mã số sinh viên hợp lệ.");
      return;
    }
    if (me?.role === "ADMIN" && adminOverride && !reason.trim()) {
      toast.error("Admin override yêu cầu nêu lý do.");
      return;
    }
    addStudent.mutate();
  };

  const requestRemoval = (entry: RosterEntry) => {
    const removeReason = window.prompt(`Lý do xóa ${entry.fullName} khỏi lớp (không bắt buộc):`) ?? undefined;
    if (removeReason === undefined) return;
    removeStudent.mutate({ id: entry.studentId, removeReason: removeReason.trim() });
  };

  if (!Number.isInteger(courseId) || courseId <= 0) return <p className="p-8 text-danger">Mã khóa học không hợp lệ.</p>;

  return <main className="mx-auto max-w-6xl space-y-6 px-4 py-8">
    <div className="flex flex-wrap items-start justify-between gap-3">
      <div><Link to={me?.role === "ADMIN" ? "/admin/courses" : "/my-courses"} className="text-sm text-link">← Quay lại</Link><h1 className="mt-2 text-2xl font-bold text-fg">Danh sách sinh viên</h1><p className="mt-1 text-sm text-fg-muted">Quản lý ghi danh cho khóa học #{courseId}.</p></div>
      <label className="flex items-center gap-2 text-sm text-fg-muted"><input type="checkbox" checked={includeInactive} onChange={(e) => setIncludeInactive(e.target.checked)} /> Hiện cả đã rút/xóa</label>
    </div>

    <form onSubmit={submit} className="rounded-2xl border border-border bg-surface p-4">
      <h2 className="font-semibold text-fg">Thêm sinh viên bằng mã số</h2>
      <div className="mt-3 grid gap-3 md:grid-cols-[minmax(0,1fr)_minmax(0,2fr)_auto]">
        <input value={studentId} onChange={(e) => setStudentId(e.target.value)} inputMode="numeric" placeholder="Mã số sinh viên" className="rounded-xl border border-border bg-surface px-3 py-2 text-sm" />
        <input value={reason} onChange={(e) => setReason(e.target.value)} maxLength={1000} placeholder={adminOverride ? "Lý do override (bắt buộc)" : "Lý do (không bắt buộc)"} className="rounded-xl border border-border bg-surface px-3 py-2 text-sm" />
        <button disabled={addStudent.isPending} className="rounded-xl bg-primary px-4 py-2 text-sm font-semibold text-on-primary disabled:opacity-50">{addStudent.isPending ? "Đang thêm..." : "Thêm vào lớp"}</button>
      </div>
      {me?.role === "ADMIN" && <label className="mt-3 flex items-center gap-2 text-sm text-fg-muted"><input type="checkbox" checked={adminOverride} onChange={(e) => setAdminOverride(e.target.checked)} /> Override khi khóa đăng ký đã đóng</label>}
      {addStudent.isError && <p className="mt-2 text-sm text-danger">{getErrorMessage(addStudent.error, "Không thể thêm sinh viên.")}</p>}
    </form>

    <section className="overflow-hidden rounded-2xl border border-border bg-surface">
      {roster.isLoading ? <p className="p-6 text-fg-muted">Đang tải danh sách...</p> : roster.isError ? <p className="p-6 text-danger">{getErrorMessage(roster.error, "Không tải được danh sách sinh viên.")}</p> : roster.data?.length === 0 ? <p className="p-6 text-fg-muted">Chưa có sinh viên nào.</p> : <div className="overflow-x-auto"><table className="w-full min-w-[760px] text-left text-sm"><thead className="bg-surface-muted text-fg-muted"><tr><th className="px-4 py-3">Sinh viên</th><th className="px-4 py-3">Email</th><th className="px-4 py-3">Trạng thái</th><th className="px-4 py-3">Ghi danh</th><th className="px-4 py-3" /></tr></thead><tbody>{roster.data?.map((entry) => <tr key={entry.enrollmentId} className="border-t border-border"><td className="px-4 py-3"><p className="font-medium text-fg">{entry.fullName}</p><p className="text-xs text-fg-muted">#{entry.studentId} · {entry.username} · TK {entry.accountStatus}</p></td><td className="px-4 py-3 text-fg-muted">{entry.email}</td><td className="px-4 py-3"><span className={entry.status === "ACTIVE" ? "text-emerald-600" : "text-fg-muted"}>{entry.status}</span></td><td className="px-4 py-3 text-fg-muted">{formatDate(entry.enrolledAt)}</td><td className="px-4 py-3">{entry.status === "ACTIVE" && <button type="button" disabled={removeStudent.isPending} onClick={() => requestRemoval(entry)} className="text-danger hover:underline disabled:opacity-50">Xóa khỏi lớp</button>}</td></tr>)}</tbody></table></div>}
    </section>
  </main>;
}

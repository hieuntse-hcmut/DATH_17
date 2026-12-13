import { useState, type FormEvent } from "react";
import { Link, useNavigate } from "react-router";
import { postApi, putApi } from "~/config/axiosClient";
import { getErrorMessage } from "~/utils/getErrorMessage";

type Course = {
  id: number;
  title: string;
  description: string | null;
  publicationState: "DRAFT" | "PENDING_REVIEW" | "PUBLISHED" | "ARCHIVED";
  enrollmentOpen: boolean;
  reviewNote: string | null;
};

export default function CourseCreate() {
  const navigate = useNavigate();
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [sendForReview, setSendForReview] = useState(false);
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);
  const [draftCreated, setDraftCreated] = useState(false);

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (!title.trim()) { setError("Tên khóa học không được để trống."); return; }
    setSaving(true); setError("");
    try {
      const course = await postApi<Course>("/courses", { title: title.trim(), description: description.trim() || null });
      if (sendForReview) {
        try {
          await putApi(`/courses/${course.id}`, {
            title: course.title,
            description: course.description,
            publicationState: "PENDING_REVIEW",
            enrollmentOpen: false,
            reviewNote: null,
          });
        } catch (cause) {
          setDraftCreated(true);
          setError("Đã tạo bản nháp nhưng chưa gửi được duyệt. Hãy khởi động lại backend, rồi gửi duyệt từ Khóa học của tôi.");
          return;
        }
      }
      navigate("/my-courses");
    } catch (cause) {
      setError(getErrorMessage(cause, "Không thể tạo khóa học."));
    } finally { setSaving(false); }
  };

  return <main className="mx-auto max-w-2xl space-y-6 px-4 py-8">
    <div><Link to="/my-courses" className="text-sm text-link">← Khóa học của tôi</Link><h1 className="mt-2 text-2xl font-bold text-fg">Tạo khóa học</h1><p className="mt-1 text-sm text-fg-muted">Khóa học chỉ là bản nháp hoặc chờ admin duyệt; bạn không thể tự công khai hay mở đăng ký.</p></div>
    <form onSubmit={submit} className="space-y-5 rounded-2xl border border-border bg-surface p-5">
      <label className="block text-sm font-semibold text-fg">Tên khóa học<input value={title} onChange={(e) => setTitle(e.target.value)} maxLength={255} className="mt-2 w-full rounded-xl border border-border bg-surface px-3 py-2 font-normal" /></label>
      <label className="block text-sm font-semibold text-fg">Mô tả<textarea value={description} onChange={(e) => setDescription(e.target.value)} className="mt-2 min-h-28 w-full rounded-xl border border-border bg-surface px-3 py-2 font-normal" /></label>
      <label className="flex items-start gap-2 text-sm text-fg-muted"><input type="checkbox" checked={sendForReview} onChange={(e) => setSendForReview(e.target.checked)} className="mt-1" /> Gửi admin duyệt ngay sau khi tạo</label>
      {error && <p className="text-sm text-danger">{error}</p>}
      <button disabled={saving || draftCreated} className="rounded-xl bg-primary px-4 py-2.5 text-sm font-semibold text-on-primary disabled:opacity-50">{saving ? "Đang lưu..." : draftCreated ? "Đã lưu bản nháp" : sendForReview ? "Tạo và gửi duyệt" : "Lưu bản nháp"}</button>
      {draftCreated && <Link to="/my-courses" className="ml-3 text-sm text-link">Về Khóa học của tôi</Link>}
    </form>
  </main>;
}

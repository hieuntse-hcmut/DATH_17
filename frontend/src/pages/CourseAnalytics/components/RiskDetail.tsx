import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { getApi, postApi } from "~/config/axiosClient";
import type { StudentRiskResponse } from "../services/courseAnalytics.type";

interface Detail {
  history: { id: number; score: number; level: string; assessedAt: string }[];
  factors: { type: string; value: number; description: string }[];
  interventions: { id: number; description: string; status: string; createdAt: string }[];
}

export function RiskDetail({ courseId, student, onClose }: {
  courseId: number;
  student: StudentRiskResponse;
  onClose: () => void;
}) {
  const [message, setMessage] = useState("");
  const client = useQueryClient();
  const path = `/analytics/courses/${courseId}/students/${student.studentId}`;
  const key = ["courseAnalytics", "detail", courseId, student.studentId];
  const detail = useQuery({ queryKey: key, queryFn: () => getApi<Detail>(`${path}/risk-detail`) });
  const send = useMutation({
    mutationFn: () => postApi<boolean>(`${path}/interventions`, { message }),
    onSuccess: () => {
      setMessage("");
      return client.invalidateQueries({ queryKey: key });
    },
  });
  const history = detail.data?.history ?? [];
  const canSend = ["HIGH", "MEDIUM"].includes(history[0]?.level ?? "");

  return (
    <section className="space-y-4 border-b border-border p-5" aria-label="Chi tiết rủi ro">
      <div className="flex items-center justify-between">
        <h3 className="font-bold">Chi tiết — {student.fullName}</h3>
        <button type="button" onClick={onClose}>Đóng</button>
      </div>
      {detail.isLoading && <p>Đang tải...</p>}
      {detail.isError && <p role="alert">{detail.error.message}</p>}
      {detail.data && <>
        <h4 className="font-semibold">Yếu tố rủi ro</h4>
        {detail.data.factors.length === 0 && <p>Chưa đủ dữ liệu đánh giá.</p>}
        {detail.data.factors.map((factor) => (
          <p key={factor.type}>{factor.description}: {factor.value}</p>
        ))}
        <h4 className="font-semibold">Lịch sử điểm rủi ro</h4>
        <div className="max-h-64 overflow-auto space-y-2">
          {history.map((row) => (
            <div key={row.id}>
              <p>{row.assessedAt} — {row.score} / 100 ({row.level})</p>
              <div className="h-2 rounded bg-surface-muted"><div className="h-2 rounded bg-primary" style={{ width: `${row.score}%` }} /></div>
            </div>
          ))}
        </div>
        <h4 className="font-semibold">Lịch sử hỗ trợ</h4>
        {detail.data.interventions.map((item) => <p key={item.id}>{item.createdAt} — {item.description} ({item.status})</p>)}
        {canSend && <form className="space-y-2" onSubmit={(event) => { event.preventDefault(); send.mutate(); }}>
          <label htmlFor="support-message">Thông điệp hỗ trợ sinh viên</label>
          <textarea id="support-message" className="block w-full rounded border border-border bg-surface p-2" value={message} maxLength={2000} required onChange={(event) => setMessage(event.target.value)} />
          <button type="submit" disabled={send.isPending || !message.trim()} className="rounded bg-primary px-4 py-2 text-white disabled:opacity-50">Gửi thông báo</button>
        </form>}
        {send.isSuccess && <p role="status">Đã gửi thông báo.</p>}
        {send.isError && <p role="alert">{send.error.message}</p>}
      </>}
    </section>
  );
}

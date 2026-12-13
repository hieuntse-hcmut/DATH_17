import { useQuery } from "@tanstack/react-query";
import { getApi } from "~/config/axiosClient";

type AuditLog = {
  id: number;
  actorUsername: string;
  targetUsername: string | null;
  action: string;
  reason: string | null;
  createdAt: string;
};

export default function AuditLogs() {
  const logs = useQuery({
    queryKey: ["audit-logs"],
    queryFn: () => getApi<AuditLog[]>("/admin/users/audit-logs", { size: 100 }),
  });
  return <main className="mx-auto max-w-6xl space-y-6 px-4 py-6">
    <header><p className="text-sm font-semibold text-primary">QUẢN TRỊ HỆ THỐNG</p><h1 className="mt-1 text-3xl font-bold text-fg">Nhật ký quản trị</h1><p className="mt-2 text-sm text-fg-muted">Lịch sử chỉ-đọc các thao tác quan trọng của quản trị viên.</p></header>
    {logs.isLoading ? <p>Đang tải nhật ký...</p> : logs.isError ? <p role="alert" className="text-danger">Không tải được nhật ký. Hãy thử lại.</p> : (
      <div className="overflow-x-auto rounded-2xl border border-border bg-surface">
        <table className="w-full min-w-[720px] text-left text-sm"><thead className="border-b border-border bg-surface-muted text-xs uppercase text-fg-muted"><tr><th className="p-4">Thời điểm</th><th className="p-4">Người thực hiện</th><th className="p-4">Tài khoản tác động</th><th className="p-4">Hành động</th><th className="p-4">Chi tiết</th></tr></thead>
          <tbody>{logs.data?.map((log) => <tr key={log.id} className="border-b border-border last:border-0"><td className="p-4 text-fg-muted">{new Date(log.createdAt).toLocaleString("vi-VN")}</td><td className="p-4 font-medium">@{log.actorUsername}</td><td className="p-4">{log.targetUsername ? `@${log.targetUsername}` : "—"}</td><td className="p-4"><span className="rounded-full bg-primary-soft px-2.5 py-1 text-xs font-semibold text-primary">{log.action}</span></td><td className="p-4 text-fg-muted">{log.reason ?? "—"}</td></tr>)}</tbody>
        </table>
        {logs.data?.length === 0 && <p className="p-8 text-center text-fg-muted">Chưa có thao tác quản trị nào.</p>}
      </div>
    )}
  </main>;
}

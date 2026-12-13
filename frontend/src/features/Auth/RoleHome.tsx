import { Navigate } from "react-router";
import { useMe } from "~/services/me.query";

export default function RoleHome() {
  const { data: me, isLoading } = useMe();
  if (isLoading) return <div className="p-8 text-center text-fg-muted">Đang tải...</div>;
  return <Navigate to={me?.role === "ADMIN" ? "/admin" : "/dashboard"} replace />;
}

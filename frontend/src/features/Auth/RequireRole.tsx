import { Navigate, Outlet, useLocation } from "react-router";
import { useMe } from "~/services/me.query";

type Role = "STUDENT" | "LECTURER" | "ADMIN";

export default function RequireRole({ roles }: { roles: Role[] }) {
  const location = useLocation();
  const { data: me, isLoading, isError } = useMe();

  if (isLoading) return <div className="p-8 text-center text-fg-muted">Đang kiểm tra quyền truy cập...</div>;
  if (isError || !me) return <Navigate to="/login" replace state={{ from: location }} />;
  if (!roles.includes(me.role as Role)) return <Navigate to={me.role === "ADMIN" ? "/admin" : "/"} replace />;

  return <Outlet />;
}

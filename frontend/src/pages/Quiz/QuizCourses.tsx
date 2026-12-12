import { Link } from "react-router";
import { useQuery } from "@tanstack/react-query";
import { useTranslation } from "react-i18next";
import { getApi } from "~/config/axiosClient";
import { useMe } from "~/services/me.query";
import { useGetMyCourses } from "~/pages/MyCourses/services/myCourses.query";

export default function QuizCourses() {
  const { t } = useTranslation("quiz");
  const me = useMe();
  const staff = me.data?.role === "LECTURER" || me.data?.role === "ADMIN";
  const enrolled = useGetMyCourses({ enabled: me.data?.role === "STUDENT" });
  const managed = useQuery({
    queryKey: ["managedAnalyticsCourses", me.data?.role],
    queryFn: () => getApi<{ courseId: number; courseTitle: string }[]>("/analytics/courses"),
    enabled: staff,
  });
  const courses = staff
    ? managed.data?.map(c => ({ id: c.courseId, title: c.courseTitle }))
    : enrolled.data;
  const loading = me.isLoading || (staff ? managed.isLoading : enrolled.isLoading);
  const error = me.isError || (staff ? managed.isError : enrolled.isError);

  return (
    <section className="mx-auto max-w-4xl space-y-4 p-6">
      <h1 className="text-2xl font-bold text-fg">{t("list.title")}</h1>
      {loading && <p>…</p>}
      {error && <p className="text-danger">{t("list.loadError")}</p>}
      {!loading && !error && !courses?.length && <p>{t("list.empty")}</p>}
      {courses?.map(course => (
        <Link
          key={course.id}
          to={`/courses/${course.id}/quizzes`}
          className="block rounded-xl border border-border bg-surface p-5 font-semibold text-link"
        >
          {course.title}
        </Link>
      ))}
    </section>
  );
}

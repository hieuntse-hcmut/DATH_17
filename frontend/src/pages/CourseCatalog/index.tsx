import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Link } from "react-router";
import { getApi, postApi } from "~/config/axiosClient";
import { getErrorMessage } from "~/utils/getErrorMessage";

type Course = { id: number; title: string; description: string | null; enrollmentOpen: boolean };
type MyCourse = { id: number };

export default function CourseCatalog() {
  const queryClient = useQueryClient();
  const courses = useQuery({
    queryKey: ["course-catalog"],
    queryFn: () => getApi<Course[]>("/courses"),
    refetchOnMount: "always",
    refetchOnWindowFocus: "always",
  });
  // This matches the existing My Courses cache key.
  const mine = useQuery({
    queryKey: ["progess-list"],
    queryFn: () => getApi<MyCourse[]>("/courses/me"),
    refetchOnMount: "always",
    refetchOnWindowFocus: "always",
  });
  const enroll = useMutation({
    mutationFn: (id: number) => postApi(`/courses/${id}/enroll`),
    onSuccess: (_result, courseId) => {
      // Hide the course immediately, then synchronize both views with the API.
      queryClient.setQueryData<Course[]>(["course-catalog"], (items) =>
        items?.filter((course) => course.id !== courseId),
      );
      queryClient.invalidateQueries({ queryKey: ["progess-list"] });
      queryClient.invalidateQueries({ queryKey: ["course-catalog"] });
    },
  });

  const enrolledIds = new Set((mine.data ?? []).map((course) => course.id));
  const availableCourses = (courses.data ?? []).filter(
    (course) => !enrolledIds.has(course.id),
  );

  if (courses.isLoading || mine.isLoading) {
    return <main className="mx-auto max-w-6xl px-4 py-8">{"\u0110ang t\u1ea3i..."}</main>;
  }
  if (courses.isError || mine.isError) {
    return <main className="mx-auto max-w-6xl px-4 py-8 text-danger">{"Kh\u00f4ng t\u1ea3i \u0111\u01b0\u1ee3c danh m\u1ee5c."}</main>;
  }

  return (
    <main className="mx-auto max-w-6xl space-y-6 px-4 py-8">
      <Link to="/my-courses" className="text-link">{"\u2190 Kh\u00f3a h\u1ecdc c\u1ee7a t\u00f4i"}</Link>
      <div>
        <h1 className="text-2xl font-bold">{"Danh m\u1ee5c kh\u00f3a h\u1ecdc"}</h1>
        <p className="text-fg-muted">{"\u0110\u0103ng k\u00fd c\u00e1c kh\u00f3a h\u1ecdc \u0111ang m\u1edf."}</p>
      </div>
      {availableCourses.length === 0 ? (
        <p className="rounded-xl border border-dashed border-border p-6 text-fg-muted">
          {"B\u1ea1n \u0111\u00e3 \u0111\u0103ng k\u00fd t\u1ea5t c\u1ea3 kh\u00f3a h\u1ecdc hi\u1ec7n c\u00f3."}
        </p>
      ) : (
        <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {availableCourses.map((course) => (
            <article key={course.id} className="rounded-2xl border border-border bg-surface p-5">
              <h2 className="font-bold">{course.title}</h2>
              <p className="mt-2 min-h-10 text-sm text-fg-muted">
                {course.description ?? "Ch\u01b0a c\u00f3 m\u00f4 t\u1ea3."}
              </p>
              <button
                type="button"
                disabled={!course.enrollmentOpen || enroll.isPending}
                onClick={() => enroll.mutate(course.id)}
                className="mt-4 rounded-xl bg-primary px-4 py-2 text-sm font-semibold text-on-primary disabled:opacity-50"
              >
                {course.enrollmentOpen ? "\u0110\u0103ng k\u00fd" : "\u0110\u00e3 \u0111\u00f3ng \u0111\u0103ng k\u00fd"}
              </button>
              {enroll.isError && enroll.variables === course.id && (
                <p className="mt-2 text-xs text-danger">
                  {getErrorMessage(enroll.error, "Kh\u00f4ng th\u1ec3 \u0111\u0103ng k\u00fd.")}
                </p>
              )}
            </article>
          ))}
        </section>
      )}
    </main>
  );
}

import { useTranslation } from "react-i18next";
import { useNavigate } from "react-router";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowRight } from "@fortawesome/free-solid-svg-icons";
import type { DashboardCourse } from "../services/home.type";
import { getCourseCover } from "~/utils/courseCover";

interface Props {
    course: DashboardCourse;
    staff: boolean;
}

export default function CourseCard({ course, staff }: Props) {
    const { t } = useTranslation("home");
    const navigate = useNavigate();
    const destination = staff
        ? `/courses/${course.courseId}/lessons`
        : course.lastLessonId
            ? `/courses/${course.courseId}/lessons/${course.lastLessonId}`
            : `/courses/${course.courseId}/lessons`;

    return (
        <article className="flex flex-col rounded-2xl border border-border bg-surface p-3 shadow-sm">
            <img
                src={getCourseCover(course.courseTitle, course.courseId)}
                alt=""
                className="aspect-16/10 w-full rounded-xl object-cover"
            />
            <div className="mt-3 flex-1 px-1">
                <h3 className="line-clamp-2 min-h-12 text-base font-bold leading-snug text-fg">
                    {course.courseTitle}
                </h3>
                {course.courseDescription && (
                    <p className="mt-1 truncate text-xs text-fg-muted">
                        {course.courseDescription}
                    </p>
                )}
                {!staff && course.totalLessons != null && (
                    <p className="mt-2 text-xs text-fg-muted">
                        {t("course.lessons", {
                            done: course.completedLessons ?? 0,
                            total: course.totalLessons,
                        })}
                    </p>
                )}
            </div>
            <button
                type="button"
                onClick={() => navigate(destination)}
                className="mt-3 flex items-center justify-center gap-2 rounded-xl bg-primary-soft px-4 py-2.5 text-sm font-semibold text-primary hover:bg-primary hover:text-on-primary"
            >
                {staff ? t("course.manage") : t("course.continue")}
                <FontAwesomeIcon icon={faArrowRight} />
            </button>
        </article>
    );
}

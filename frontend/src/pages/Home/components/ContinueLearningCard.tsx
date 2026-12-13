import { useTranslation } from "react-i18next";
import { useNavigate } from "react-router";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faPlay } from "@fortawesome/free-solid-svg-icons";

import type { CourseProgress, DashboardCourse } from "../services/home.type";
import ProgressBar from "./ProgressBar";
import { getCourseCover } from "~/utils/courseCover";

interface Props {
    course: DashboardCourse;
    progress?: CourseProgress;
}

export default function ContinueLearningCard({ course, progress }: Props) {
    const { t } = useTranslation("home");
    const navigate = useNavigate();
    const lessonId = progress?.resumeLessonId ?? course.lastLessonId;
    const destination = lessonId
        ? `/courses/${course.courseId}/lessons/${lessonId}`
        : `/courses/${course.courseId}/lessons`;
    const percent = Math.round(course.progressPercent ?? 0);
    const lessonTitle = progress?.resumeLessonTitle ?? course.lastLessonTitle;
    const lesson = progress?.lessons.find((entry) => entry.lessonId === lessonId);

    return (
        <section className="rounded-3xl border border-border bg-surface p-5 shadow-sm sm:p-6">
            <span className="inline-flex rounded-md bg-primary px-2.5 py-1 font-label text-xs font-semibold text-on-primary">
                {t("continue.badge")}
            </span>

            <div className="mt-4 grid gap-5 md:grid-cols-[280px_1fr]">
                <button
                    type="button"
                    aria-label={t("continue.resume")}
                    onClick={() => navigate(destination)}
                    className="relative aspect-video overflow-hidden rounded-2xl bg-primary"
                >
                    <img src={getCourseCover(course.courseTitle, course.courseId)} alt="" className="absolute inset-0 h-full w-full object-cover opacity-80" />
                    <span className="absolute inset-0 bg-black/20" />
                    <span className="absolute inset-0 grid place-items-center text-on-primary">
                        <FontAwesomeIcon icon={faPlay} className="text-3xl" />
                    </span>
                    {progress && progress.resumePosition > 0 && (
                        <span className="absolute bottom-2 left-2 rounded-md bg-black/70 px-2 py-0.5 text-xs text-white">
                            {t("continue.savedPosition", { position: progress.resumePosition })}
                        </span>
                    )}
                </button>

                <div className="min-w-0">
                    <p className="text-sm font-semibold text-primary">{course.courseTitle}</p>
                    {lesson?.chapterTitle && (
                        <p className="mt-2 text-xs text-fg-muted">{lesson.chapterTitle}</p>
                    )}
                    <h2 className="mt-2 text-xl font-bold leading-snug text-fg">
                        {lessonTitle ?? t("continue.resume")}
                    </h2>
                    <div className="mt-5 flex items-center justify-between text-xs">
                        <span className="text-fg-muted">{t("continue.courseProgress")}</span>
                        <span className="font-semibold text-primary">
                            {t("continue.percentDone", { percent })}
                        </span>
                    </div>
                    <div className="mt-1.5">
                        <ProgressBar value={percent} label={t("continue.courseProgress")} />
                    </div>
                </div>
            </div>

            <div className="mt-5 flex flex-wrap justify-end gap-2 rounded-2xl bg-surface-muted px-4 py-3">
                <button
                    type="button"
                    onClick={() => navigate(`/courses/${course.courseId}/lessons`)}
                    className="rounded-xl border border-border bg-surface px-4 py-2 text-sm font-medium text-fg hover:bg-primary-soft"
                >
                    {t("continue.viewDetail")}
                </button>
                <button
                    type="button"
                    onClick={() => navigate(destination)}
                    className="flex items-center gap-2 rounded-xl bg-primary px-4 py-2 text-sm font-semibold text-on-primary hover:bg-primary-hover"
                >
                    <FontAwesomeIcon icon={faPlay} />
                    {t("continue.resume")}
                </button>
            </div>
        </section>
    );
}

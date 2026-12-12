import { Link } from "react-router";
import { useTranslation } from "react-i18next";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faChevronRight } from "@fortawesome/free-solid-svg-icons";

import { useMe } from "~/services/me.query";
import GreetingHeader from "./components/GreetingHeader";
import ContinueLearningCard from "./components/ContinueLearningCard";
import CourseCard from "./components/CourseCard";
import { useDashboardCourses, useDashboardProgress } from "./services/home.query";

export default function Home() {
    const { t } = useTranslation("home");
    const me = useMe();
    const role = me.data?.role;
    const staff = role === "LECTURER" || role === "ADMIN";
    const courses = useDashboardCourses(role);
    const courseList = courses.data ?? [];
    const recent = !staff
        ? courseList.find((course) => course.lastLessonId != null) ?? courseList[0]
        : undefined;
    const progress = useDashboardProgress(recent?.courseId, role);
    const isLoading = me.isLoading || courses.isLoading;
    const isError = me.isError || courses.isError;

    return (
        <div className="mx-auto w-full max-w-6xl space-y-8 px-4 py-8 sm:px-6">
            <GreetingHeader name={me.data?.fullName ?? me.data?.username ?? ""} />

            {isLoading && <p className="text-fg-muted">{t("courses.loading")}</p>}
            {isError && (
                <div role="alert" className="space-y-2 text-danger">
                    <p>{t("courses.loadError")}</p>
                    <button type="button" onClick={() => void courses.refetch()} className="underline">
                        {t("courses.retry")}
                    </button>
                </div>
            )}

            {!isLoading && !isError && recent && (
                <ContinueLearningCard course={recent} progress={progress.data} />
            )}

            {!isLoading && !isError && (
                <section aria-labelledby="my-courses">
                    <div className="mb-4 flex items-end justify-between gap-3">
                        <div>
                            <h2 id="my-courses" className="text-xl font-bold text-fg">
                                {t("courses.title")}
                            </h2>
                            <p className="text-sm text-fg-muted">
                                {staff
                                    ? t("courses.managed", { count: courseList.length })
                                    : t("courses.subtitle", { count: courseList.length })}
                            </p>
                        </div>
                        <Link
                            to="/my-courses"
                            className="flex items-center gap-1 text-sm font-semibold text-link hover:underline"
                        >
                            {t("courses.viewAll")}
                            <FontAwesomeIcon icon={faChevronRight} />
                        </Link>
                    </div>

                    {courseList.length === 0 && (
                        <p className="text-sm text-fg-muted">{t("courses.empty")}</p>
                    )}
                    <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
                        {courseList.slice(0, 4).map((course) => (
                            <CourseCard key={course.courseId} course={course} staff={staff} />
                        ))}
                    </div>
                </section>
            )}
        </div>
    );
}

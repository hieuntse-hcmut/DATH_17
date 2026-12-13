import { Link, useSearchParams } from "react-router";
import { useMe } from "~/services/me.query";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { getApi, postApi, putApi } from "~/config/axiosClient";
import { useEffect, useMemo, useState } from "react";
import { useTranslation } from "react-i18next";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faChevronRight } from "@fortawesome/free-solid-svg-icons";

import CourseCard from "./components/CourseCard";
import CourseToolbar from "./components/CourseToolbar";
import { useGetMyCourses } from "./services/myCourses.query";
import type {
    CourseSort,
    CourseView,
    ICourse,
    CourseTab
} from "./services/myCourses.type";

const normalize = (s: string) =>
    s
        .normalize("NFD")
        .replace(/[\u0300-\u036f]/g, "")
        .replace(/đ/g, "d")
        .toLowerCase();

const sortCourses = (list: ICourse[], sort: CourseSort) =>
    [...list].sort((a, b) => {
        const byName = a.title.localeCompare(b.title, "vi");

        if (sort === "name") return byName;

        if (sort === "progress") {
            return (b.progressPercent - a.progressPercent) || byName;
        }

        // recent: ưu tiên lastAccessedAt, nếu chưa học thì dùng enrolledAt
        // const ta = toTime(a.lastAccessedAt) || toTime(a.enrolledAt);
        // const tb = toTime(b.lastAccessedAt) || toTime(b.enrolledAt);
        // return (tb - ta) || byName;
        return byName;
    });

export default function MyCoursesPage() {
    const { t } = useTranslation("myCourses");
    const { data: me } = useMe();
    const staff = me?.role === "LECTURER" || me?.role === "ADMIN";
    const queryClient = useQueryClient();
    type ManagedCourse = { id: number; title: string; description: string | null; publicationState: "DRAFT" | "PENDING_REVIEW" | "PUBLISHED" | "ARCHIVED"; enrollmentOpen: boolean; reviewNote: string | null };
    const lecturerCourses = useQuery({
        queryKey: ["lecturer-courses"],
        queryFn: () => getApi<ManagedCourse[]>("/courses"),
        enabled: me?.role === "LECTURER",
    });
    const submitForReview = useMutation({
        mutationFn: (course: ManagedCourse) => putApi(`/courses/${course.id}`, {
            title: course.title,
            description: course.description,
            publicationState: "PENDING_REVIEW",
            enrollmentOpen: false,
            reviewNote: null,
        }),
        onSuccess: () => queryClient.invalidateQueries({ queryKey: ["lecturer-courses"] }),
    });
    const withdraw = useMutation({
        mutationFn: (courseId: number) => postApi(`/courses/${courseId}/withdraw`, {}),
        onSuccess: (_result, courseId) => {
            // Update the active list immediately; the query key is kept as-is
            // for compatibility with the existing My Courses hook.
            queryClient.setQueryData<ICourse[]>(["progess-list"], (courses) =>
                courses?.filter((course) => course.id !== courseId),
            );
            queryClient.invalidateQueries({ queryKey: ["progess-list"] });
            queryClient.invalidateQueries({ queryKey: ["course-catalog"] });
        },
    });
    const managed = useQuery({
        queryKey: ["managedAnalyticsCourses", me?.role],
        queryFn: () => getApi<{ courseId: number; courseTitle: string }[]>("/analytics/courses"),
        enabled: staff,
    });
    const { data, isLoading, isError, refetch } = useGetMyCourses({
        staleTime: 0,
        refetchOnMount: "always",
        refetchOnWindowFocus: "always",
    });

    const [tab, setTab] = useState<CourseTab>("learning");
    const [searchParams] = useSearchParams();
    const [keyword, setKeyword] = useState(() => searchParams.get("search") ?? "");

    useEffect(() => {
        setKeyword(searchParams.get("search") ?? "");
    }, [searchParams]);
    const [sort, setSort] = useState<CourseSort>("name");
    const [view, setView] = useState<CourseView>("grid");

    const { learning, completed } = useMemo(() => {
        const courses = Array.isArray(data) ? data : [];
        return {
            learning: courses.filter((c) => c.progressPercent !== 100),
            completed: courses.filter((c) => c.progressPercent === 100),
        };
    }, [data]);

    const visible = useMemo(() => {
        const source = tab === "learning" ? learning : completed;
        const q = normalize(keyword.trim());
        const filtered = q
            ? source.filter((c) =>
                  normalize(
                      `${c.title} ${c.instructorName}`,
                  ).includes(q),
              )
            : source;
        return sortCourses(filtered, sort);
    }, [tab, learning, completed, keyword, sort]);

    return (
        <div className="mx-auto flex w-full max-w-6xl flex-col gap-6 px-4 py-6 md:px-6">
            {staff && (
                <section className="rounded-xl border border-border bg-surface p-4">
                    <h2 className="font-semibold">Learning Analytics</h2>
                    {me?.role === "LECTURER" && <Link to="/courses/new" className="mt-2 inline-flex rounded-lg bg-primary px-3 py-2 text-sm font-semibold text-on-primary">Tạo khóa học</Link>}
                    {me?.role === "LECTURER" && lecturerCourses.data?.map((course) => (
                        <div key={course.id} className="mt-3 flex flex-wrap items-center gap-2 border-t border-border pt-3 text-sm">
                            <span className="font-medium">{course.title}</span>
                            <span className="text-fg-muted">{course.publicationState}</span>
                            {course.reviewNote && <span className="text-amber-600">Phản hồi: {course.reviewNote}</span>}
                            {course.publicationState === "DRAFT" && <button type="button" disabled={submitForReview.isPending} onClick={() => submitForReview.mutate(course)} className="rounded-lg border border-primary px-2 py-1 text-xs font-semibold text-primary disabled:opacity-50">Gửi duyệt</button>}
                        </div>
                    ))}
                    {managed.isLoading && <p>Đang tải khóa học...</p>}
                    {managed.isError && <p>Không tải được khóa học.</p>}
                    {managed.data?.map((course) => (
                        <Link key={course.courseId} className="block py-2 text-primary" to={`/courses/${course.courseId}/analytics`}>
                            {course.courseTitle} — Analytics
                        </Link>
                    ))}
                </section>
            )}
            {/* Breadcrumb */}
            <nav
                aria-label="breadcrumb"
                className="hidden items-center gap-1 text-xs text-fg-subtle md:flex"
            >
                <span>{t("breadcrumb.study")}</span>
                <FontAwesomeIcon
                    icon={faChevronRight}
                    className="text-[12px]"
                    aria-hidden
                />
                <span className="font-medium text-fg-muted">
                    {t("breadcrumb.current")}
                </span>
            </nav>

            {/* Header */}
            <div className="flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
                <div>
                    <h1 className="text-2xl font-bold text-fg md:text-3xl">
                        {t("title")}
                    </h1>
                    <p className="mt-1 max-w-xl text-sm text-fg-muted">
                        {t("subtitle")}
                    </p>
                    {!staff && <p className="mt-2 text-xs text-fg-subtle">Chỉ hiển thị các khóa học bạn đang ghi danh. Khóa học mới có ở Danh mục khóa học.</p>}
                </div>
                {!staff && <Link to="/courses" className="inline-flex items-center rounded-xl bg-primary px-4 py-2.5 text-sm font-semibold text-on-primary hover:bg-primary-hover">Đăng ký khóa học</Link>}
            </div>

            <CourseToolbar
                tab={tab}
                onTabChange={setTab}
                learningCount={learning.length}
                completedCount={completed.length}
                keyword={keyword}
                onKeywordChange={setKeyword}
                sort={sort}
                onSortChange={setSort}
                view={view}
                onViewChange={setView}
            />

            {/* Content */}
            {isLoading ? (
                <div
                    className="grid gap-6 md:grid-cols-2 xl:grid-cols-3"
                    aria-busy="true"
                >
                    {Array.from({ length: 3 }).map((_, i) => (
                        <div
                            key={i}
                            className="h-96 animate-pulse rounded-2xl border border-border bg-surface-muted"
                        />
                    ))}
                </div>
            ) : isError ? (
                <div className="flex flex-col items-center gap-3 rounded-2xl border border-border bg-surface p-10 text-center">
                    <p className="text-sm text-fg-muted">{t("error.load")}</p>
                    <button
                        type="button"
                        onClick={() => refetch()}
                        className="rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-on-primary hover:bg-primary-hover"
                    >
                        {t("error.retry")}
                    </button>
                </div>
            ) : visible.length === 0 ? (
                <div className="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-border bg-surface p-10 text-center">
                    <p className="text-sm text-fg-muted">
                        {keyword.trim()
                            ? t("empty.search", { keyword: keyword.trim() })
                            : t(
                                  tab === "learning"
                                      ? "empty.learning"
                                      : "empty.completed",
                              )}
                    </p>
                    {!keyword.trim() && tab === "learning" && (
                        <button
                            type="button"
                            className="rounded-lg bg-primary-soft px-4 py-2 text-sm font-semibold text-primary hover:bg-primary/20"
                        >
                            {t("empty.cta")}
                        </button>
                    )}
                </div>
            ) : (
                <div
                    className={
                        view === "grid"
                            ? "grid items-stretch gap-6 md:grid-cols-2 xl:grid-cols-3"
                            : "flex flex-col gap-4"
                    }
                >
                    {visible.map((course) => (
                        <CourseCard
                            key={course.id}
                            course={course}
                            layout={view}
                            showAnalytics={staff}
                            onWithdraw={me?.role === "STUDENT" ? (course) => {
                                if (window.confirm(`Rời khóa học "${course.title}"? Bạn có thể đăng ký lại nếu khóa còn mở.`)) {
                                    withdraw.mutate(course.id);
                                }
                            } : undefined}
                            isWithdrawing={withdraw.isPending && withdraw.variables === course.id}
                        />
                    ))}
                </div>
            )}
        </div>
    );
}

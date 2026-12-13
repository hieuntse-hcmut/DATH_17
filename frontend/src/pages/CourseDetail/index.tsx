import { faChevronLeft, faBookOpen } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { useLayoutEffect, useMemo, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, useNavigate, useParams } from "react-router";
import CurriculumPanel from "./components/CurriculumPanel";
import LessonActions from "./components/LessonActions";
import MaterialsTab from "./components/MaterialsTab";
import VideoPlayer from "./components/VideoPlayer";
import { useCourseTocWithProgress } from "./services/useCourseProgress";
import { useGetCourse, useGetMaterials } from "./services/courseDetail.query";
import { postCompleteLesson, putLesson } from "./services/courseDetail.api";
import { useQueryClient } from "@tanstack/react-query";
import { putApi } from "~/config/axiosClient";
import type { IPostCompleteLesson } from "./services/courseDetail.type";
import { getSentPosition, saveProgress } from "./services/progress.api";
import { isVideoMaterial } from "./services/material.util";
import { useMe } from "~/services/me.query";

export default function CourseDetailPage() {
    const { t } = useTranslation("courseDetail");
    const navigate = useNavigate();
    const params = useParams();
    const { data: me, isLoading: isMeLoading } = useMe();

    const courseId = params.courseId ? Number(params.courseId) : undefined;
    const lessonId = params.lessonId ? Number(params.lessonId) : undefined;

    const isStudent = me?.role === "STUDENT";
    const { data, isLoading } = useCourseTocWithProgress(courseId, isStudent);
    const { data: course } = useGetCourse(courseId, isStudent);

    // --- State (phải khai báo trước mọi early return) ---
    const [tocOpen, setTocOpen] = useState(false);
    const [completedIds, setCompletedIds] = useState<Set<number>>(new Set());
    const queryClient = useQueryClient();
    const [completionPending, setCompletionPending] = useState(false);
    const [completionError, setCompletionError] = useState("");
    const syncingVideoLengths = useRef(new Set<number>());

    const chapters = data?.chapters;
    const progressSummary = data?.progressSummary; // undefined với non-student

    // Danh sách bài học phẳng; chuẩn hóa `completed`, `lastPosition` để không lỗi kiểu
    const flat = useMemo(
        () =>
            chapters?.flatMap((c) =>
                c.lessons.map((l) => ({
                    ...l,
                    completed: "completed" in l ? Boolean(l.completed) : false,
                    lastPosition:
                        "lastPosition" in l ? Number(l.lastPosition) : 0,
                    chapter: c,
                })),
            ) ?? [],
        [chapters],
    );

    // Bài hiện tại: URL -> bài học dở (resume) -> bài chưa hoàn thành đầu tiên -> bài đầu
    const current =
        flat.find((l) => l.id === lessonId) ??
        flat.find((l) => l.id === progressSummary?.resumeLessonId) ??
        flat.find((l) => !l.completed) ??
        flat[0];

    const { data: materials, isLoading: materialsLoading } = useGetMaterials(
        courseId,
        current?.chapterId,
        current?.id,
    );

    const { canUnderstoodClick, videoUrl, videoTitle } = useMemo(() => {
        const video = materials?.find(isVideoMaterial);
        // Bài video (theo contentType hoặc có file video) phải xem đủ mới được hoàn thành
        const isVideoLesson = !!video;
        return {
            canUnderstoodClick: !isVideoLesson,
            videoUrl: video?.fileUrl,
            videoTitle: video?.title,
        };
    }, [materials]);

    // Mục lục desktop: đứng yên theo màn hình
    const asideRef = useRef<HTMLElement>(null);
    const [asideTop, setAsideTop] = useState(16);

    useLayoutEffect(() => {
        const measure = () => {
            const el = asideRef.current;
            if (!el || el.offsetParent === null) return;
            setAsideTop(
                Math.round(el.getBoundingClientRect().top + window.scrollY),
            );
        };
        measure();
        window.addEventListener("resize", measure);
        return () => window.removeEventListener("resize", measure);
    }, [data]);

    const goTo = (id: number) => {
        navigate(`/courses/${courseId}/lessons/${id}`);
        setTocOpen(false);
    };

    // --- Early returns (sau tất cả hooks) ---
    if (isMeLoading || isLoading || !data || !chapters) {
        return <div className="p-8 text-center text-fg-muted">...</div>;
    }

    if (!current) {
        if (!isStudent) {
            return (
                <div className="mx-auto w-full max-w-5xl space-y-5 px-4 py-8">
                    <Link to="/my-courses" className="text-sm text-link">← Khóa học của tôi</Link>
                    <div>
                        <h1 className="text-2xl font-bold text-fg">{course?.title ?? "Khóa học mới"}</h1>
                        <p className="mt-1 text-sm text-fg-muted">Khóa học chưa có bài học. Hãy tạo chương đầu tiên, sau đó thêm lesson vào chương đó.</p>
                    </div>
                    <CurriculumPanel
                        chapters={chapters}
                        currentLessonId={0}
                        completedIds={completedIds}
                        completedCount={0}
                        totalLessons={0}
                        onSelectLesson={goTo}
                        isStudent={false}
                        courseId={courseId}
                        courseTitle={course?.title}
                    />
                </div>
            );
        }
        return (
            <div className="p-8 text-center text-fg-muted">{t("notFound")}</div>
        );
    }

    const index = flat.findIndex((l) => l.id === current.id);

    // Bài vừa bấm "đã hiểu" ở FE nhưng server chưa ghi nhận
    const extraDone = [...completedIds].filter(
        (id) => !flat.find((l) => l.id === id)?.completed,
    ).length;
    const completedCount = (progressSummary?.completedLessons ?? 0) + extraDone;
    const totalLessons = progressSummary?.totalLessons ?? flat.length;

    const panel = (
        <CurriculumPanel
            chapters={chapters}
            currentLessonId={current.id}
            completedIds={completedIds}
            completedCount={completedCount}
            totalLessons={totalLessons}
            defaultOpenChapterId={current.chapter.id}
            onSelectLesson={goTo}
            isStudent={isStudent}
            courseId={courseId}
            courseTitle={course?.title}
        />
    );

    const refreshProgress = () =>
        queryClient.invalidateQueries({ queryKey: ["course-progress", courseId] });

    const handleUnderstood = async () => {
        if (!isStudent || materialsLoading || completionPending) return;

        setCompletionPending(true);
        setCompletionError("");
        try {
            const isPdf = materials?.some((material) =>
                material.fileType?.toUpperCase() === "PDF"
                || (material.fileType?.toUpperCase() === "DOCUMENT"
                    && (current.totalLength ?? 0) > 0),
            );
            let result: IPostCompleteLesson;
            if (isPdf) {
                if (!current.totalLength || current.totalLength <= 0) {
                    throw new Error("PDF page count is not configured.");
                }
                result = await putApi<IPostCompleteLesson>(
                    `/lessons/${current.id}/progress`,
                    { position: current.totalLength },
                );
            } else {
                result = await postCompleteLesson(current.id);
            }

            if (!result.completed) {
                throw new Error("The server has not confirmed completion.");
            }
            setCompletedIds((prev) => new Set(prev).add(current.id));
            await refreshProgress();
        } catch (error) {
            setCompletionError(error instanceof Error ? error.message : "Unable to save progress.");
        } finally {
            setCompletionPending(false);
        }
    };

    return (
        <div className="mx-auto w-full max-w-[1280px] px-0 pb-28 sm:px-4 lg:pb-8">
            {/* Breadcrumb */}
            <nav className="flex flex-wrap items-center gap-x-3 gap-y-1 px-4 py-3 text-sm sm:px-0">
                <Link
                    to="/my-courses"
                    className="flex items-center gap-1.5 font-medium text-link"
                >
                    <FontAwesomeIcon icon={faChevronLeft} className="text-xs" />
                    {progressSummary?.courseTitle || course?.title}
                </Link>
                <span className="hidden h-4 w-px bg-border sm:block" />
                <span className="text-fg-muted">
                    {current.chapter.title.split(":")[0]}
                </span>
                <span className="truncate font-semibold text-fg">
                    {current.title}
                </span>
                {me?.role === "LECTURER" && (
                    <Link to={`/courses/${courseId}/roster`} className="ml-auto text-link">
                        Danh sách sinh viên
                    </Link>
                )}
            </nav>

            <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_340px]">
                {/* Cột chính */}
                <section className="overflow-hidden border-border bg-surface lg:rounded-2xl lg:border lg:shadow-sm">
                    {videoUrl && (
                        <VideoPlayer
                            key={current.id}
                            videoUrl={videoUrl}
                            title={videoTitle ?? current.title}
                            startAt={Math.max(
                                current.lastPosition,
                                getSentPosition(current.id),
                            )}
                            onOpenToc={() => setTocOpen(true)}
                            onProgress={(p) => {
                                if (!isStudent) {
                                    const duration = Math.round(p.duration);
                                    if ((me?.role === "LECTURER" || me?.role === "ADMIN")
                                        && courseId && duration > 0 && !current.totalLength
                                        && !syncingVideoLengths.current.has(current.id)) {
                                        syncingVideoLengths.current.add(current.id);
                                        void putLesson(courseId, current.chapterId, current.id, {
                                            title: current.title,
                                            orderIndex: current.orderIndex,
                                            contentType: "VIDEO",
                                            totalLength: duration,
                                        }).then(() => queryClient.invalidateQueries({
                                            queryKey: ["course-toc", courseId],
                                        })).catch((error: unknown) => {
                                            syncingVideoLengths.current.delete(current.id);
                                            setCompletionError(error instanceof Error ? error.message : "Unable to sync video duration.");
                                        });
                                    }
                                    return;
                                }
                                const id = current.id;
                                saveProgress(id, p.furthest, p.duration)
                                    .then((res) => {
                                        if (res?.completed) {
                                            void refreshProgress();
                                            setCompletedIds((prev) =>
                                                prev.has(id)
                                                    ? prev
                                                    : new Set(prev).add(id),
                                            );
                                        }
                                    })
                                    .catch((error: unknown) => {
                                        setCompletionError(error instanceof Error ? error.message : "Unable to save video progress.");
                                    });
                            }}
                        />
                    )}
                    <div className="flex justify-end px-4 pt-3 sm:px-6 lg:hidden">
                        <button
                            type="button"
                            onClick={() => setTocOpen(true)}
                            className="flex items-center gap-1.5 rounded-lg bg-surface-muted px-3 py-1.5 font-label text-xs font-medium text-fg"
                        >
                            <FontAwesomeIcon icon={faBookOpen} aria-hidden />
                            {t('toc')}
                        </button>
                    </div>
                    <div className="space-y-5 p-4 sm:p-6">
                        <h1 className="text-xl font-bold leading-snug text-fg sm:text-3xl">
                            {current.title}
                        </h1>

                        <MaterialsTab
                            key={current.id}
                            courseId={courseId}
                            chapterId={current.chapterId}
                            lessonId={current.id}
                            lessonTitle={current.title}
                            isStudent={isStudent}
                            materials={materials}
                            loading={materialsLoading}
                        />

                        {/* Action bar: cố định đáy ở mobile, nằm cuối card ở desktop */}
                        <div className="fixed inset-x-0 bottom-16 z-20 border-t border-border bg-surface/95 p-3 backdrop-blur md:static md:border-0 md:bg-transparent md:p-0">
                            {completionError && (
                                <p role="alert" className="mb-2 text-sm text-red-500">{completionError}</p>
                            )}
                            <LessonActions
                                hasPrev={index > 0}
                                hasNext={index < flat.length - 1}
                                understood={isStudent && !materialsLoading && canUnderstoodClick && !completionPending && !current.completed && !completedIds.has(current.id)}
                                onPrev={() => goTo(flat[index - 1].id)}
                                onNext={() => goTo(flat[index + 1].id)}
                                onUnderstood={handleUnderstood}
                            />
                        </div>
                    </div>
                </section>

                {/* Mục lục: desktop, cố định theo màn hình */}
                <aside ref={asideRef} className="hidden lg:block">
                    <div
                        data-toc-scroll
                        className="fixed w-[340px] overflow-y-auto"
                        style={{
                            top: asideTop,
                            maxHeight: `calc(100vh - ${asideTop}px - 1rem)`,
                        }}
                    >
                        {panel}
                    </div>
                </aside>
            </div>

            {/* Mục lục: bottom sheet mobile */}
            {tocOpen && (
                <div className="fixed inset-0 z-30 lg:hidden">
                    <button
                        type="button"
                        aria-label={t("close")}
                        className="absolute inset-0 bg-black/50"
                        onClick={() => setTocOpen(false)}
                    />
                    <div
                        data-toc-scroll
                        className="absolute inset-x-0 bottom-0 max-h-[80vh] overflow-y-auto rounded-t-2xl bg-surface p-3 mb-16"
                    >
                        {panel}
                    </div>
                </div>
            )}
        </div>
    );
}

// TODO: add stale time for all

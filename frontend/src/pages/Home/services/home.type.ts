export interface DashboardCourse {
    courseId: number;
    courseTitle: string;
    courseDescription?: string;
    progressPercent?: number;
    completedLessons?: number;
    totalLessons?: number;
    lastAccessedAt?: string | null;
    lastLessonId?: number | null;
    lastLessonTitle?: string | null;
}

export interface CourseProgress {
    courseId: number;
    courseTitle: string;
    progressPercent: number;
    resumeLessonId: number | null;
    resumeLessonTitle: string | null;
    resumePosition: number;
    lessons: Array<{
        lessonId: number;
        lessonTitle: string;
        chapterTitle: string;
        contentType: string;
    }>;
}

// Legacy demo data type; the dashboard no longer renders demo lessons.
export interface CurrentLesson {
    courseTitle: string;
    chapter: number;
    title: string;
    description: string;
    thumbnail?: string;
    position: string;
    duration: string;
    progress: number;
    attachmentCount: number;
    studiedHoursAgo: number;
}

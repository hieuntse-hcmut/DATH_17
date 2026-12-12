import { useQuery } from "@tanstack/react-query";
import {
    getCourseProgress,
    getManagedCourses,
    getStudentCourses,
} from "./home.api";

export const useDashboardCourses = (role?: string) =>
    useQuery({
        queryKey: ["dashboard-courses", role],
        queryFn: () => role === "STUDENT"
            ? getStudentCourses()
            : getManagedCourses(),
        enabled: role === "STUDENT" || role === "LECTURER" || role === "ADMIN",
    });

export const useDashboardProgress = (courseId?: number, role?: string) =>
    useQuery({
        queryKey: ["dashboard-progress", courseId],
        queryFn: () => getCourseProgress(courseId!),
        enabled: role === "STUDENT" && courseId != null,
    });

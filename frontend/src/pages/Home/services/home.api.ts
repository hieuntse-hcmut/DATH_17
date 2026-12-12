import { getApi } from "~/config/axiosClient";
import type { CourseProgress, DashboardCourse } from "./home.type";

export const getStudentCourses = () =>
    getApi<DashboardCourse[]>("/progress/me");

export const getManagedCourses = () =>
    getApi<DashboardCourse[]>("/analytics/courses");

export const getCourseProgress = (courseId: number) =>
    getApi<CourseProgress>(`/courses/${courseId}/progress/me`);

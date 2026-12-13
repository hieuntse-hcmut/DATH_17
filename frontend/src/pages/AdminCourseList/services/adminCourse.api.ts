import { getApi, putApi } from "~/config/axiosClient";
import type { ICourseResponse, UpdateCoursePayload } from "./adminCourse.type";

export const getCourses = (): Promise<ICourseResponse[]> => {
  return getApi<ICourseResponse[]>("/courses");
};

export const updateCourse = (courseId: number, payload: UpdateCoursePayload) =>
  putApi<ICourseResponse>(`/courses/${courseId}`, payload);

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { getCourses, updateCourse } from "./adminCourse.api";
import type { UpdateCoursePayload } from "./adminCourse.type";

export const ADMIN_COURSES_QUERY_KEY = ["admin-courses"] as const;

export const useGetCourses = () => {
  return useQuery({
    queryKey: ADMIN_COURSES_QUERY_KEY,
    queryFn: getCourses,
    staleTime: 0,
    refetchOnMount: "always",
    refetchOnWindowFocus: "always",
  });
};

export const useUpdateCourse = () => {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ courseId, payload }: { courseId: number; payload: UpdateCoursePayload }) => updateCourse(courseId, payload),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ADMIN_COURSES_QUERY_KEY }),
  });
};

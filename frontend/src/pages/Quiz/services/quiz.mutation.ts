import { useQueryClient, useMutation } from "@tanstack/react-query";
import type { IQuizCreatePayload, QuizDetail, IQuizQuestionPayload, QuizQuestion } from "./quiz.type";
import { postApi, putApi } from "~/config/axiosClient";

export const useCreateQuiz = (courseId: number) => {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (p: IQuizCreatePayload) =>
      postApi<QuizDetail>(`/courses/${courseId}/quizzes`, p),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["quizzes", courseId] }),
  });
};

export const useCreateQuestion = (courseId: number) =>
  useMutation({
    mutationFn: (p: IQuizQuestionPayload) =>
      postApi<QuizQuestion>(`/courses/${courseId}/questions`, p),
  });

export const usePublishQuestion = (courseId: number, quizId: number) => {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: () =>
      postApi<QuizDetail>(`/courses/${courseId}/quizzes/${quizId}/publish`),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["quizzes", courseId] }),
  });
};
export const useUpdateQuiz = (courseId: number, quizId: number) => {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (payload: IQuizCreatePayload) =>
      putApi<QuizDetail>(`/courses/${courseId}/quizzes/${quizId}`, payload),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ["quizzes", courseId] });
      void queryClient.invalidateQueries({ queryKey: ["quizDetail", courseId, quizId] });
    },
  });
};

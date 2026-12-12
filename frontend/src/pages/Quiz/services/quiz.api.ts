import { getApi, postApi, putApi } from "../../../config/axiosClient";
import type {
  AnswerMap,
  AttemptResult,
  AttemptStart,
  AttemptSummary,
  Quiz,
  QuizDetail,
  QuizQuestion,
  IQuizQuestionPayload,
  QuizStatistics
} from "./quiz.type";

export const quizApi = {
  questions: (courseId: number) =>
    getApi<QuizQuestion[]>(`/courses/${courseId}/questions`),

  createQuestion: (courseId: number, data: IQuizQuestionPayload) =>
    postApi<QuizQuestion>(`/courses/${courseId}/questions`, data),

  updateQuestion: (courseId: number, id: number, data: IQuizQuestionPayload) =>
    putApi<QuizQuestion>(`/courses/${courseId}/questions/${id}`, data),

  quizQuestions: (courseId: number, quizId: number) =>
    getApi<QuizQuestion[]>(`/courses/${courseId}/quizzes/${quizId}/questions`),

  createQuizQuestion: (courseId: number, quizId: number, data: IQuizQuestionPayload) =>
    postApi<QuizQuestion>(`/courses/${courseId}/quizzes/${quizId}/questions`, data),

  updateQuizQuestion: (courseId: number, quizId: number, questionId: number, data: IQuizQuestionPayload) =>
    putApi<QuizQuestion>(`/courses/${courseId}/quizzes/${quizId}/questions/${questionId}`, data),

  stats: (courseId: number, quizId: number) =>
    getApi<QuizStatistics>(`/courses/${courseId}/quizzes/${quizId}/statistics`),

  list: (courseId: number) => getApi<Quiz[]>(`/courses/${courseId}/quizzes`),

  /** Lịch sử các lượt làm của sinh viên hiện tại trong khóa học */
  myAttempts: (courseId: number) =>
    getApi<AttemptSummary[]>(`/courses/${courseId}/my-attempts`),

  /** Bắt đầu lượt mới hoặc tiếp tục lượt đang làm dở */
  start: (courseId: number, quizId: number, password?: string) =>
    postApi<AttemptStart>(`/courses/${courseId}/quizzes/${quizId}/attempts`, { password }),

  /** Tự động lưu đáp án */
  saveAnswers: (
    courseId: number,
    quizId: number,
    attemptId: number,
    answers: AnswerMap,
  ) =>
    putApi<void>(
      `/courses/${courseId}/quizzes/${quizId}/attempts/${attemptId}/answers`,
      { answers },
    ),

  submit: (
    courseId: number,
    quizId: number,
    attemptId: number,
    answers: AnswerMap,
  ) =>
    postApi<AttemptResult>(
      `/courses/${courseId}/quizzes/${quizId}/attempts/${attemptId}/submit`,
      { answers },
    ),
};

export const getQuizByIndex = (courseId: number, quizId: number) => getApi<QuizDetail>(`/courses/${courseId}/quizzes/${quizId}`)

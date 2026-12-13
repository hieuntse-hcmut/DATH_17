import { lazy } from "react";
import { createBrowserRouter, Navigate } from "react-router";

import MainLayout from "~/layouts/Main.layout";

// Lazy load components
const pages = {
    Home: lazy(() => import("~/pages/Home")),
    Auth: lazy(() => import("~/pages/Auth")),
    MyCourses: lazy(() => import("~/pages/MyCourses")),
    CourseDetail: lazy(() => import("~/pages/CourseDetail")),
    CourseAnalytics: lazy(() => import("~/pages/CourseAnalytics")),
    QuizCourses: lazy(() => import("~/pages/Quiz/QuizCourses")),
    QuizList: lazy(() => import("~/pages/Quiz")),
    QuizAttempt: lazy(() => import("~/pages/Quiz/components/QuizAttempt")),
    QuestionBank: lazy(() => import("~/pages/Quiz/QuestionBank")),
    QuizStatistics: lazy(() => import("~/pages/Quiz/QuizStatistics")),
    Profile: lazy(() => import("~/pages/Profile")),
    AdminLayout: lazy(() => import("~/layouts/Admin.layout")),
    UserList: lazy(() => import("~/pages/UserList")),
    AdminCourseList: lazy(() => import("~/pages/AdminCourseList")),
};

export const router = createBrowserRouter([
    {
        path: "/",
        element: <MainLayout />,
        children: [
            { index: true, element: <pages.Home /> },
            { path: "my-courses", element: <pages.MyCourses /> },
            { path: "quizzes", element: <pages.QuizCourses /> },
            { path: "courses/:courseId/quizzes", element: <pages.QuizList /> },
            { path: "courses/:courseId/quizzes/:quizId", element: <pages.QuizAttempt /> },
            { path: "courses/:courseId/quizzes/:quizId/questions", element: <pages.QuestionBank /> },
            { path: "courses/:courseId/quizzes/:quizId/statistics", element: <pages.QuizStatistics /> },
            { path: "courses/:courseId/analytics", element: <pages.CourseAnalytics /> },
            {
                path: "courses/:courseId/lessons/:lessonId?",
                element: <pages.CourseDetail />,
            },
            { path: "profile", element: <pages.Profile /> },
            { path: "discuss", element: <Navigate to="/my-courses" replace /> },
        ],
    },
    {
        path: "/admin",
        element: <pages.AdminLayout />,
        children: [
            { index: true, element: <Navigate to="users" replace /> },
            { path: "users", element: <pages.UserList /> },
            { path: "courses", element: <pages.AdminCourseList /> },
        ],
    },
    {
        path: "/login",
        element: <pages.Auth isLogin={true} />,
    },
    {
        path: "/register",
        element: <pages.Auth isLogin={false} />,
    },
]);
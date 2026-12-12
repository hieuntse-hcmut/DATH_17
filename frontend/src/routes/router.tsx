import { lazy } from "react";
import { createBrowserRouter } from "react-router";

import MainLayout from "~/layouts/Main.layout";

// Lazy load components
const Home = lazy(() => import("~/pages/Home"));
const Auth = lazy(() => import("~/pages/Auth"));
const MyCourses = lazy(() => import("~/pages/MyCourses"));
const CourseDetail = lazy(() => import("~/pages/CourseDetail"));
const CourseAnalytics = lazy(() => import("~/pages/CourseAnalytics"));
const QuizCourses = lazy(() => import("~/pages/Quiz/QuizCourses"));
const QuizList = lazy(() => import("~/pages/Quiz"));
const QuizAttempt = lazy(() => import("~/pages/Quiz/components/QuizAttempt"));
const QuestionBank = lazy(() => import("~/pages/Quiz/QuestionBank"));
const QuizStatistics = lazy(() => import("~/pages/Quiz/QuizStatistics"));
const Discuss = lazy(() => import("~/components/Discuss"));

export const router = createBrowserRouter([
    {
        path: "/",
        element: <MainLayout />,
        children: [
            { index: true, element: <Home /> },
            { path: "my-courses", element: <MyCourses /> },
            { path: "quizzes", element: <QuizCourses /> },
            { path: "courses/:courseId/quizzes", element: <QuizList /> },
            { path: "courses/:courseId/quizzes/:quizId", element: <QuizAttempt /> },
            { path: "courses/:courseId/quizzes/:quizId/questions", element: <QuestionBank /> },
            { path: "courses/:courseId/quizzes/:quizId/statistics", element: <QuizStatistics /> },
            { path: "courses/:courseId/analytics", element: <CourseAnalytics /> },
            {
                path: "courses/:courseId/lessons/:lessonId?",
                element: <CourseDetail />,
            },
            { 
              path: '/discuss',
              element: <Discuss />,
            },
            //   {
            //     path: '/example',
            //     element: <div>Example Page</div>,
            //     children: []
            //   } => example routes
        ],
    },
    {
        path: "/login",
        element: <Auth isLogin={true} />,
    },
    {
        path: "/register",
        element: <Auth isLogin={false} />,
    },
]);
import { lazy } from "react";
import { createBrowserRouter } from "react-router";

import MainLayout from "~/layouts/Main.layout";
import AdminLayout from "~/layouts/Admin.layout";
import RequireRole from "~/features/Auth/RequireRole";
import RoleHome from "~/features/Auth/RoleHome";
import CourseLegacyRedirect from "~/features/CourseLegacyRedirect";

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
const AdminDashboard = lazy(() => import("~/pages/AdminDashboard"));
const UserList = lazy(() => import("~/pages/UserList"));
const AdminCourseList = lazy(() => import("~/pages/AdminCourseList"));
const Profile = lazy(() => import("~/pages/Profile"));
const GradesPage = lazy(() => import("~/pages/AcademicRecords").then((module) => ({ default: module.GradesPage })));
const SchedulePage = lazy(() => import("~/pages/AcademicRecords").then((module) => ({ default: module.SchedulePage })));
const CourseCatalog = lazy(() => import("~/pages/CourseCatalog"));
const CourseRoster = lazy(() => import("~/pages/CourseRoster"));
const CourseCreate = lazy(() => import("~/pages/CourseCreate"));
const AuditLogs = lazy(() => import("~/pages/AuditLogs"));

export const router = createBrowserRouter([
    {
        path: "/",
        element: <MainLayout />,
        children: [
            { index: true, element: <RoleHome /> },
            {
                element: <RequireRole roles={["STUDENT", "LECTURER"]} />,
                children: [
                    { path: "dashboard", element: <Home /> },
                    { path: "my-courses", element: <MyCourses /> },
                    { path: "quizzes", element: <QuizCourses /> },
                    { path: "courses/:courseId/quizzes", element: <QuizList /> },
                    { path: "courses/:courseId/quizzes/:quizId", element: <QuizAttempt /> },
                    { path: "courses/:courseId/quizzes/:quizId/questions", element: <QuestionBank /> },
                    { path: "courses/:courseId/quizzes/:quizId/statistics", element: <QuizStatistics /> },
                    { path: "courses/:courseId/lessons/:lessonId?", element: <CourseDetail /> },
                    { path: "courses/:courseId", element: <CourseLegacyRedirect /> },
                ],
            },
            { element: <RequireRole roles={["STUDENT", "LECTURER", "ADMIN"]} />, children: [
                { path: "profile", element: <Profile /> },
            ] },
            { element: <RequireRole roles={["STUDENT"]} />, children: [
                { path: "courses", element: <CourseCatalog /> },
                { path: "grades", element: <GradesPage /> },
                { path: "schedule", element: <SchedulePage /> },
            ] },
            { element: <RequireRole roles={["LECTURER"]} />, children: [
                { path: "courses/new", element: <CourseCreate /> },
                { path: "courses/:courseId/analytics", element: <CourseAnalytics /> },
            ] },
            { element: <RequireRole roles={["LECTURER", "ADMIN"]} />, children: [{ path: "courses/:courseId/roster", element: <CourseRoster /> }] },
        ],
    },
    {
        path: "/admin",
        element: <RequireRole roles={["ADMIN"]} />,
        children: [{ element: <AdminLayout />, children: [
            { index: true, element: <AdminDashboard /> },
            { path: "users", element: <UserList /> },
            { path: "courses", element: <AdminCourseList /> },
            { path: "audit-logs", element: <AuditLogs /> },
        ] }],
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

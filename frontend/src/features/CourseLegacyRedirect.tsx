import { Navigate, useParams } from "react-router";

/** Supports notification links created before the lesson route was introduced. */
export default function CourseLegacyRedirect() {
  const { courseId } = useParams();
  return <Navigate to={`/courses/${courseId}/lessons`} replace />;
}

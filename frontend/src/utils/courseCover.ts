import algorithmsCover from "~/assets/course-covers/algorithms.png";
import databaseCover from "~/assets/course-covers/database.png";
import microservicesCover from "~/assets/course-covers/microservices.png";
import webDevelopmentCover from "~/assets/course-covers/web-development.png";

const algorithmKeywords = ["dữ liệu", "thuật toán", "algorithm"];
const databaseKeywords = ["database", "sql", "cơ sở dữ liệu"];
const microservicesKeywords = ["microservice", "docker", "kubernetes", "cloud"];

export const getCourseCover = (title: string, id: number) => {
  const normalized = title.toLocaleLowerCase("vi-VN");
  if (databaseKeywords.some((keyword) => normalized.includes(keyword))) return databaseCover;
  if (microservicesKeywords.some((keyword) => normalized.includes(keyword))) return microservicesCover;
  if (algorithmKeywords.some((keyword) => normalized.includes(keyword))) return algorithmsCover;
  return id % 2 === 0 ? algorithmsCover : webDevelopmentCover;
};

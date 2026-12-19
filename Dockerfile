# Stage 1: Build WAR with Maven (excludes local-only runner classes)
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml .
COPY src ./src

# Exclude standalone local runner if present
RUN rm -rf src/main/java/com/feedback/runner

RUN mvn -B -DskipTests clean package

# Stage 2: Run on Apache Tomcat 9
FROM tomcat:9.0-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=build /app/target/student-feedback-system.war /usr/local/tomcat/webapps/ROOT.war

# Bind to PORT env var when provided by cloud hosts (e.g. Render)
ENV PORT=8080
EXPOSE 8080

CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT}\\\"/g\" /usr/local/tomcat/conf/server.xml && catalina.sh run"]

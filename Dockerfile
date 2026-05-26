# Multi-stage Dockerfile for a Spring Boot (Maven) application
# Builder stage: build the application with Maven
FROM maven:3.9.6-eclipse-temurin-17 AS builder
WORKDIR /workspace

# Copy Maven files first to leverage Docker layer caching if dependencies don't change
COPY pom.xml ./
COPY pom.xml .
# If your project uses the Maven wrapper or .mvn directory, include them for caching
COPY .mvn .mvn
COPY mvnw mvnw

# Copy source and build
COPY src ./src

# Build the application (skip tests to speed up image builds; remove -DskipTests to run tests)
RUN mvn -B -DskipTests package

# Runtime stage: use a small Java runtime image
FROM eclipse-temurin:17-jre

# Optional: set a non-root user (uncomment to use)
# RUN useradd -m appuser && mkdir /app && chown appuser:appuser /app
# USER appuser
WORKDIR /app

# Copy the executable jar from the builder stage
ARG JAR_FILE=target/*.jar
COPY --from=builder /workspace/${JAR_FILE} app.jar

# Expose default Spring Boot port
EXPOSE 8080

# Recommended: allow JVM options through environment variable
ENV JAVA_OPTS="-Xms256m -Xmx512m"

ENTRYPOINT ["sh","-c","java $JAVA_OPTS -jar /app/app.jar"]

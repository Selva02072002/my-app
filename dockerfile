
# ===========
# Build stage
# ===========
FROM eclipse-temurin:17-jdk AS builder

# Install Maven (use Maven wrapper if you prefer)
RUN apt-get update && apt-get install -y --no-install-recommends maven \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Cache dependencies first
COPY pom.xml .
RUN mvn -B -e -q -DskipTests dependency:go-offline

# Copy source and build
COPY src ./src
RUN mvn -B -e -q -DskipTests clean package

# ========
# Runtime
# ========
FROM eclipse-temurin:17-jre-alpine

# Set a non-root user for better security (optional)
RUN addgroup -S app && adduser -S app -G app
USER app

WORKDIR /app

# Copy fat jar from builder stage
COPY --from=builder /app/target/demo-1.0.0.jar app.jar

# Container-friendly JVM options:
# -XX:+UseContainerSupport is on by default in Java 10+, so we tune memory fractions.
# PreferGraal/GC options if needed; here we use G1GC which is default in Java 17.
ENV JAVA_OPTS="\
  -XX:+UseStringDeduplication \
  -XX:+UnlockExperimentalVMOptions \
  -XX:ActiveProcessorCount=0 \
  -XX:+TieredCompilation \
  -XX:+UseContainerSupport \
  -XX:MaxRAMPercentage=75 \
  -XX:InitialRAMPercentage=25 \
  -XX:MinRAMPercentage=25 \
  -Djava.security.egd=file:/dev/./urandom \
  -Dserver.shutdown=graceful \
"

# Expose service port
EXPOSE 8080

# Healthcheck (simple TCP)
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD nc -z localhost 8080 || exit 1

# Print runtime info and start app
ENTRYPOINT ["/bin/sh","-c","echo \"Starting app with JAVA_OPTS=$JAVA_OPTS\" && exec java $JAVA_OPTS -jar app.jar"]

FROM alpine:3.20 AS newrelic-agent
ADD --chmod=0444 https://download.newrelic.com/newrelic/java-agent/newrelic-agent/current/newrelic.jar /newrelic.jar

FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:21-jre-jammy
COPY --from=newrelic-agent /newrelic.jar /opt/newrelic/newrelic.jar
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --create-home app
WORKDIR /app
COPY --from=build --chown=app:app /app/target/wealth-manager-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8080
USER app
ENTRYPOINT ["java", "-Djava.net.preferIPv4Stack=true", "-javaagent:/opt/newrelic/newrelic.jar", "-jar", "app.jar"]

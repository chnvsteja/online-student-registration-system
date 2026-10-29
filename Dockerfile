
FROM maven:3.9.9-eclipse-temurin-8 AS build

WORKDIR /app
COPY pom.xml .
COPY src ./src

ENV MAVEN_OPTS="-Xms32m -Xmx192m -XX:MaxMetaspaceSize=128m"

RUN mvn -B clean package -DskipTests

FROM tomcat:9.0-jdk8-temurin

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war

ENV CATALINA_OPTS="-Xms64m -Xmx256m -XX:MaxMetaspaceSize=128m"

EXPOSE 8080

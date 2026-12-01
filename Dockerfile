FROM eclipse-temurin:27-jdk-ubi10-minimal AS builder

WORKDIR /workspace

COPY gradlew .
COPY gradle/ gradle/
COPY build.gradle settings.gradle ./
COPY src/ src/

RUN chmod +x gradlew
RUN ./gradlew bootJar --no-daemon

FROM eclipse-temurin:27-jdk-ubi10-minimal AS optimizer

WORKDIR /builder
COPY --from=builder /workspace/build/libs/changed-petclinic-*-SNAPSHOT.jar application.jar

RUN java -Djarmode=tools -jar application.jar extract --layers --destination layered

FROM eclipse-temurin:27-jre-ubi10-minimal AS runtime

WORKDIR /app

COPY --from=optimizer /builder/layered/dependencies/ ./
COPY --from=optimizer /builder/layered/spring-boot-loader/ ./
COPY --from=optimizer /builder/layered/snapshot-dependencies/ ./
COPY --from=optimizer /builder/layered/application/ ./

EXPOSE 8080

USER 10001:10001

ENTRYPOINT ["java", "-jar", "application.jar", "--spring.profiles.active=postgres"]
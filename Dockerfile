FROM eclipse-temurin:27-jre-ubi10-minimal

WORKDIR /app

COPY build/libs/changed-petclinic-*-SNAPSHOT.jar /app/app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]

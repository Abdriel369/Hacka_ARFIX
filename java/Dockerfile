FROM eclipse-temurin:21-jdk
WORKDIR /app
COPY ARVoiceAPI.java .
RUN javac ARVoiceAPI.java
EXPOSE 8080
CMD java -cp /app ARVoiceAPI
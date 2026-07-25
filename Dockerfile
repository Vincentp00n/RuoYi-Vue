# 第一阶段：使用 Maven 和 JDK 17 编译项目
FROM maven:3.9-eclipse-temurin-17 AS builder

WORKDIR /build

COPY . .

RUN mvn --batch-mode --no-transfer-progress \
    clean package -DskipTests


# 第二阶段：只保留运行应用需要的 JRE 和 JAR
FROM eclipse-temurin:17-jre-jammy

ENV TZ=Asia/Shanghai

WORKDIR /app


RUN groupadd --system ruoyi \
	&& useradd --system --gid ruoyi \
		--home-dir /home/ruoyi --create-home ruoyi \
	&& mkdir -p /home/ruoyi/logs /app/upload \
	&& chown -R ruoyi:ruoyi /home/ruoyi /app

COPY --from=builder \
    --chown=ruoyi:ruoyi \
    /build/ruoyi-admin/target/ruoyi-admin.jar \
    /app/ruoyi-admin.jar

USER ruoyi

EXPOSE 8080

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app/ruoyi-admin.jar"]

# 使用官方轻量级 Python 3.13 镜像作为基础镜像
FROM python:3.13-slim

# 全局设定工作目录为 /app
WORKDIR /app

# 从 Astral 官方镜像中高效率拷贝 uv 二进制程序，避免手动编译安装 uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# 优先拷贝项目依赖定义和锁文件，便于 Docker 缓存依赖层
COPY pyproject.toml uv.lock /app/

# 利用 uv 快速同步项目第三方依赖
# 去掉 --frozen 以便自动处理我们在重塑工作中对项目重命名（booking-app -> booking-api）导致的锁文件不同步问题
# 使用 --no-install-project 完美避开多包扁平布局下 setuptools 发现多包的打包构建错误
RUN uv sync --no-dev --no-install-project

# 将当前目录下所有代码和测试环境依赖（如 .git 文件夹）拷贝到 /app 目录下
COPY . /app

# 暴露 Web API 服务的 8000 端口
EXPOSE 8000

# 默认启动命令：通过 uv 的虚拟环境启动重塑后的 uvicorn 服务，绑定到 0.0.0.0
CMD ["uv", "run", "uvicorn", "booking_api:booking_app", "--host", "0.0.0.0", "--port", "8000"]

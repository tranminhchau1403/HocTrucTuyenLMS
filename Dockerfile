# =====================================================================
# MULTI-STAGE DOCKERFILE CHO HỆ SINH THÁI MICROSERVICES CT LMS (.NET 8)
# Cách dùng: docker build --build-arg PROJECT_NAME=API_Login -t ctlms-login .
# =====================================================================

# Stage 1: Build & Publish
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
ARG PROJECT_NAME=API_Login
WORKDIR /src

# Sao chép file solution và các csproj trước để tối ưu Docker Layer Caching
COPY ["BTL_QuanLyHocTrucTuyen/BTL_QuanLyHocTrucTuyen.sln", "BTL_QuanLyHocTrucTuyen/"]
COPY ["BTL_QuanLyHocTrucTuyen/Models/Models.csproj", "BTL_QuanLyHocTrucTuyen/Models/"]
COPY ["BTL_QuanLyHocTrucTuyen/DAL/DAL.csproj", "BTL_QuanLyHocTrucTuyen/DAL/"]
COPY ["BTL_QuanLyHocTrucTuyen/BLL/BLL.csproj", "BTL_QuanLyHocTrucTuyen/BLL/"]
COPY ["BTL_QuanLyHocTrucTuyen/API_Login/API_Login.csproj", "BTL_QuanLyHocTrucTuyen/API_Login/"]
COPY ["BTL_QuanLyHocTrucTuyen/API_Admin/API_Admin.csproj", "BTL_QuanLyHocTrucTuyen/API_Admin/"]
COPY ["BTL_QuanLyHocTrucTuyen/API_GiangVien/API_GiangVien.csproj", "BTL_QuanLyHocTrucTuyen/API_GiangVien/"]
COPY ["BTL_QuanLyHocTrucTuyen/API_SinhVien/API_SinhVien.csproj", "BTL_QuanLyHocTrucTuyen/API_SinhVien/"]
COPY ["BTL_QuanLyHocTrucTuyen/API_GateWay/API_GateWay.csproj", "BTL_QuanLyHocTrucTuyen/API_GateWay/"]

RUN dotnet restore "BTL_QuanLyHocTrucTuyen/${PROJECT_NAME}/${PROJECT_NAME}.csproj"

# Sao chép toàn bộ mã nguồn và publish ở cấu hình Release
COPY BTL_QuanLyHocTrucTuyen/ BTL_QuanLyHocTrucTuyen/
WORKDIR "/src/BTL_QuanLyHocTrucTuyen/${PROJECT_NAME}"
RUN dotnet publish "${PROJECT_NAME}.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Stage 2: Runtime Image gọn nhẹ & bảo mật (Non-root user)
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
ARG PROJECT_NAME=API_Login
WORKDIR /app

# Tạo thư mục Logs & Uploads và cấp quyền cho non-root user 'app'
RUN mkdir -p /app/Logs /app/Uploads && chown -R app:app /app

COPY --from=build /app/publish .

ENV ASPNETCORE_ENVIRONMENT=Production \
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false \
    TARGET_DLL="${PROJECT_NAME}.dll"

USER app
EXPOSE 8080

ENTRYPOINT ["sh", "-c", "dotnet ${TARGET_DLL}"]

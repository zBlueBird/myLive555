# Live555 编译指南

## ⚠️ 重要：请使用 Windows 命令行编译

由于 WSL 无法正确执行 Windows .exe 文件，请在 **Windows 命令提示符** 或 **PowerShell** 中编译。

## 🚀 编译步骤

### 1. 打开 Windows 命令提示符（CMD）

按 `Win + R`，输入 `cmd`，回车

### 2. 进入 live555 目录

```cmd
cd /d E:\Projects\HoneyComb-CES\pc_project\QtRtspServer\rtsp_windows\live555
```

### 3. 运行编译脚本

```cmd
build_mingw.bat
```

### 4. 等待编译完成

编译大约需要 2-3 分钟，成功后会显示：

```
[OK] liveMedia\libliveMedia.a
[OK] groupsock\libgroupsock.a
[OK] UsageEnvironment\libUsageEnvironment.a
[OK] BasicUsageEnvironment\libBasicUsageEnvironment.a

========================================
SUCCESS: All 4 libraries built successfully!
========================================
```

## 📝 注意事项

- ✅ 已禁用 SSL/TLS（不需要 OpenSSL）
- ✅ 使用 Qt 6.9 自带的 MinGW 13.1.0 编译器
- ✅ 生成静态库（.a 文件）用于链接到 Qt 项目

## 🐛 如果遇到错误

### 错误：找不到编译器

```cmd
REM 检查 MinGW 路径是否正确
dir D:\software\QtInstall\Tools\mingw1310_64\bin\gcc.exe
```

如果路径不对，编辑 `build_mingw.bat` 第 10 行修改路径。

### 错误：编译失败

```cmd
REM 清理后重新编译
del /s /q *.o *.a
build_mingw.bat
```

## ✅ 编译成功后

四个静态库文件将生成在以下位置：
- `liveMedia\libliveMedia.a`
- `groupsock\libgroupsock.a`
- `UsageEnvironment\libUsageEnvironment.a`
- `BasicUsageEnvironment\libBasicUsageEnvironment.a`

这些库将被 Qt 项目自动链接。

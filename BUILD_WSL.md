# Live555 编译说明（WSL 版本）

## 方式一：使用快速编译脚本（推荐）

```bash
cd /mnt/e/Projects/HoneyComb-CES/pc_project/QtRtspServer/rtsp_windows/live555
./build.sh
```

这个脚本会：
- ✅ 自动检查 MinGW 编译器
- ✅ 清理旧的编译文件
- ✅ 生成 Makefile
- ✅ 并行编译（使用所有 CPU 核心）
- ✅ 验证生成的库文件

## 方式二：手动步骤

```bash
cd /mnt/e/Projects/HoneyComb-CES/pc_project/QtRtspServer/rtsp_windows/live555

# 1. 添加 MinGW 到 PATH
export PATH="/mnt/d/software/QtInstall/Tools/mingw1310_64/bin:$PATH"

# 2. 清理旧文件
make clean
find . -name "*.o" -delete
find . -name "*.a" -delete

# 3. 生成 Makefile
./genMakefiles mingw-cross

# 4. 编译
make -j4

# 5. 验证
ls -lh liveMedia/libliveMedia.a
ls -lh groupsock/libgroupsock.a
ls -lh UsageEnvironment/libUsageEnvironment.a
ls -lh BasicUsageEnvironment/libBasicUsageEnvironment.a
```

## 预期输出

成功后应看到 4 个静态库：

```
✓ liveMedia/libliveMedia.a (约 2-3 MB)
✓ groupsock/libgroupsock.a (约 200-300 KB)
✓ UsageEnvironment/libUsageEnvironment.a (约 50-100 KB)
✓ BasicUsageEnvironment/libBasicUsageEnvironment.a (约 50-100 KB)
```

## 故障排查

### 问题 1：找不到编译器

```bash
# 检查 MinGW 路径是否正确
ls -la /mnt/d/software/QtInstall/Tools/mingw1310_64/bin/gcc.exe

# 如果路径不同，修改 build.sh 中的 MINGW_BIN 变量
```

### 问题 2：权限问题

```bash
# 确保脚本可执行
chmod +x build.sh build_mingw.sh genMakefiles

# 确保可以写入文件
chmod -R u+w .
```

### 问题 3：编译错误

```bash
# 查看详细编译日志
make V=1

# 单独编译某个模块
cd liveMedia
make
```

## 关键配置文件

- `config.mingw-cross` - MinGW 交叉编译配置
- `genMakefiles` - Makefile 生成脚本
- `build.sh` - 快速编译脚本（推荐使用）

## 编译时间

使用 `-j4` 并行编译，在现代 CPU 上大约需要 **1-3 分钟**。

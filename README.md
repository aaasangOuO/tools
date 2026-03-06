# Ubuntu 浏览器自动下滑工具

这是一个在 Ubuntu(X11) 下使用的轻量脚本，可让当前浏览器窗口自动下滑，适合阅读长页面。

## 依赖

```bash
sudo apt update
sudo apt install -y xdotool
```

## 使用

```bash
./auto_scroll.sh [选项]
```

常用参数：

- `-i, --interval`：每次下滑后的等待秒数（默认 `0.8`）
- `-s, --steps`：每轮滚轮下滑次数（默认 `4`）
- `-d, --duration`：总运行时长（秒），`0` 表示一直运行（默认 `0`）
- `-w, --window`：窗口标题关键字，脚本会先激活该窗口

示例：

```bash
# 默认速度持续下滑
./auto_scroll.sh

# 慢一点，每 1.2 秒下滑 6 格
./auto_scroll.sh -i 1.2 -s 6

# 自动激活 Firefox，并持续 30 秒
./auto_scroll.sh -w "Firefox" -d 30
```

## 停止

运行后按 `Ctrl+C` 停止。

## 注意

- 该脚本依赖 `xdotool`，通常需要在 X11 会话下使用。
- 若在 Wayland 下不可用，可切换到 X11 登录会话，或改用浏览器扩展实现自动滚动。

import shutil
import os
import stat

src_dir = r"C:\Users\leonty\Desktop\32\dtek_3_2\dtek_1_2"
dst_dir = r"D:\разаработки\antigravity\ДТЕК 12"

def main():
    if not os.path.exists(dst_dir):
        os.makedirs(dst_dir)

    # Copy files and folders, excluding some
    for item in os.listdir(src_dir):
        if item in ["build", ".dart_tool", ".idea", ".git", "windows", "linux", "macos", "web", "dtek_3_1", "dtek_1_2"]:
            continue
        s = os.path.join(src_dir, item)
        d = os.path.join(dst_dir, item)
        if os.path.isdir(s):
            shutil.copytree(s, d, dirs_exist_ok=True)
        else:
            shutil.copy2(s, d)

    # Copy APK to the root of destination
    apk_src = os.path.join(src_dir, "build", "app", "outputs", "flutter-apk", "app-release.apk")
    if os.path.exists(apk_src):
        shutil.copy2(apk_src, os.path.join(dst_dir, "app-release.apk"))
        print(f"Copied {apk_src} to {dst_dir}")
    else:
        print("APK not found to copy.")

    # Remove the garbled directory from previous errors
    mangled = r"D:\╤А╨░╨╖╨░╤А╨░╨▒╨╛╤В╨║╨╕"
    def remove_readonly(func, path, excinfo):
        os.chmod(path, stat.S_IWRITE)
        func(path)
    if os.path.exists(mangled):
        print(f"Removing garbled directory: {mangled}")
        shutil.rmtree(mangled, onerror=remove_readonly)
        print("Garbled directory removed.")

if __name__ == "__main__":
    main()

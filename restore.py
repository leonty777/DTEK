import os
import shutil

src_lib = r"c:\Users\leonty\Desktop\32\dtek_3_2\lib"
dst_lib = r"c:\Users\leonty\Desktop\32\dtek_3_2\dtek_3_1\lib"

# Remove existing broken lib in dtek_3_1
if os.path.exists(dst_lib):
    shutil.rmtree(dst_lib)

# Copy pristine lib from dtek_3_2
shutil.copytree(src_lib, dst_lib)

# Process all files in dtek_3_1/lib to change 3.2 and 3_2 to 3.1 and 3_1
for root, dirs, files in os.walk(dst_lib):
    for f in files:
        if f.endswith(".dart"):
            path = os.path.join(root, f)
            with open(path, "r", encoding="utf-8") as file:
                content = file.read()
            
            # replacements
            content = content.replace("3.2", "3.1")
            content = content.replace("3_2", "3_1")
            
            with open(path, "w", encoding="utf-8") as file:
                file.write(content)

print("Restoration complete.")

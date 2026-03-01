import os
import filecmp

dir1 = r"c:\Users\leonty\Desktop\32\dtek_3_2\lib"
dir2 = r"c:\Users\leonty\Desktop\32\dtek_3_2\dtek_3_1\lib"

def compare_dirs(d1, d2):
    dcmp = filecmp.dircmp(d1, d2)
    print("Diff in files:", dcmp.diff_files)
    print("Only in", d1, ":", dcmp.left_only)
    print("Only in", d2, ":", dcmp.right_only)
    for subdir in dcmp.common_dirs:
        compare_dirs(os.path.join(d1, subdir), os.path.join(d2, subdir))

compare_dirs(dir1, dir2)

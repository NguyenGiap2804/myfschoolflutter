import sys

try:
    import pandas as pd
    data = {
        'StudentID': ['HE180601', 'HE180601', 'HE180602', 'HE180603', 'HE180604'],
        'SubjectCode': ['PRJ301', 'PRM393', 'PRJ301', 'MAD101', 'PRM393'],
        'ClassCode': ['SE1801', 'SE1802', 'SE1801', 'IA1804', 'SE1802'],
        'DayOfWeek': [2, 4, 3, 5, 6],
        'Slot': [1, 2, 3, 4, 1],
        'Room': ['BE-101', 'BE-105', 'BE-101', 'BE-202', 'BE-105'],
        'Teacher': ['KienVT', 'HanhBTH', 'KienVT', 'TuanNV', 'HanhBTH']
    }
    df = pd.DataFrame(data)
    out_path = r'sample_class_schedule.xlsx'
    df.to_excel(out_path, index=False)
    print(f"SUCCESS: {out_path}")
except ImportError:
    print("MISSING_PANDAS")
except Exception as e:
    print(f"ERROR: {e}")

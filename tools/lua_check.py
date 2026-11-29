import re, sys

def strip(code):
    code = re.sub(r'--\[\[.*?\]\]', '', code, flags=re.S)
    code = re.sub(r'--[^\n]*', '', code)
    code = re.sub(r'"(?:[^"\\]|\\.)*"', '""', code)
    code = re.sub(r"'(?:[^'\\]|\\.)*'", "''", code)
    code = re.sub(r'\[\[.*?\]\]', '""', code, flags=re.S)
    return code

def check(path):
    code = strip(open(path, encoding='utf-8').read())
    opens = len(re.findall(r'\b(?:function|if|do|repeat)\b', code))
    closes = len(re.findall(r'\b(?:end|until)\b', code))
    return opens, closes

bad = 0
for path in sys.argv[1:]:
    o, c = check(path)
    if o != c:
        bad += 1
        print(f"MISMATCH {path}: open={o} close={c}")
    else:
        print(f"OK {path}: blocks={o}")
sys.exit(1 if bad else 0)

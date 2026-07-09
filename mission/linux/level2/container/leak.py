import time

# 의도적으로 메모리를 오래 붙잡고 있는 "말썽꾸러기" 프로세스.
# 이름만 봐도 수상하지만, 실제로는 ps aux --sort=-%mem 으로 찾아내는 연습용.
_hog = bytearray(150 * 1024 * 1024)  # 약 150MB 고정 점유
while True:
    time.sleep(3600)

import os
import sys
import subprocess
import time
import random
import requests
from datetime import datetime
from urllib.parse import urlparse, parse_qs
from collections import defaultdict
# Tự cài thư viện trước khi import để tránh lỗi: No module named 'pystyle'
def install_libraries():
    required = ['requests', 'pystyle']
    for lib in required:
        try:
            __import__(lib)
        except ImportError:
            try:
                subprocess.check_call([sys.executable, '-m', 'pip', 'install', lib])
            except Exception:
                pass

install_libraries()

# Import pystyle; nếu máy không cài được thì vẫn chạy bằng Center dự phòng
try:
    from pystyle import Colors, Colorate, Center
except ImportError:
    class Center:
        @staticmethod
        def XCenter(text):
            return text

# ===== MÀU SẮC ĐEN TRẮNG XÁM =====
do = "\033[1;31m"      # trắng sáng (thay cho đỏ)
luc = "\033[1;32m"     # xám nhạt   (thay cho xanh lá)
vang = "\033[1;33m"    # trắng sáng (thay cho vàng)
trang = "\033[1;37m"   # trắng sáng
tim = "\033[1;35m"     # xám nhạt   (thay cho tím)
xanh = "\033[1;36m"    # trắng sáng (thay cho xanh biển)
thanh = f'{do}[{trang}</>{do}] {trang}=> '
# ===================================

# Biến toàn cục
total_harvested = defaultdict(float)
wallet_balances = {'build': 0.0, 'world': 0.0, 'usdt': 0.0}
history_records = []
ACC_FILE = 'accounts.txt'

def load_accounts():
    if not os.path.exists(ACC_FILE):
        with open(ACC_FILE, 'w', encoding='utf-8') as f:
            pass
    accounts = []
    with open(ACC_FILE, 'r', encoding='utf-8') as f:
        for line in f:
            if '|' in line:
                u_id, u_key, name = line.strip().split('|')
                accounts.append({'id': u_id, 'key': u_key, 'name': name})
    return accounts

def save_accounts(accounts):
    with open(ACC_FILE, 'w', encoding='utf-8') as f:
        for acc in accounts:
            f.write(f"{acc['id']}|{acc['key']}|{acc['name']}\n")

def get_user_info(u_id, u_key):
    try:
        url = f"https://user.3games.io/user/regist?is_cwallet=1&is_mission_setting=true&time={int(time.time()*1000)}"
        headers = {'User-Id': str(u_id), 'User-Secret-Key': str(u_key)}
        r = requests.get(url, headers=headers, timeout=2)
        js = r.json()
        if js.get('code') == 200:
            return js['data']['username']
    except:
        pass
    return 'Unknown'

def update_all_wallets(accounts):
    temp_balances = {'build': 0.0, 'world': 0.0, 'usdt': 0.0}
    for acc in accounts:
        try:
            url = 'https://wallet.3games.io/api/wallet/user_asset'
            headers = {
                'User-Id': str(acc['id']),
                'User-Secret-Key': str(acc['key']),
                'Content-Type': 'application/json'
            }
            payload = {'user_id': int(acc['id']), 'source': 'home'}
            r = requests.post(url, headers=headers, json=payload, timeout=2)
            js = r.json()
            if js.get('code') == 0:
                assets = js.get('data', {}).get('user_asset', {})
                temp_balances['build'] += float(assets.get('BUILD', 0))
                temp_balances['world'] += float(assets.get('WORLD', 0))
                temp_balances['usdt'] += float(assets.get('USDT', 0))
        except:
            pass
    wallet_balances.update(temp_balances)

def thanhngang(so):
    for i in range(so):
        print(trang + '-', end='')
    print('')

def banner():
    os.system('cls' if os.name == 'nt' else 'clear')
    logo = f"""
    {xanh}██╗  ██╗██╗  ██╗████████╗ ██████╗  ██████╗ ██╗
    {trang}██║ ██╔╝██║  ██║╚══██╔══╝██╔═══██╗██╔═══██╗██║
    {xanh}█████╔╝ ███████║   ██║   ██║   ██║██║   ██║██║
    {trang}██╔═██╗ ██╔══██║   ██║   ██║   ██║██║   ██║██║
    {xanh}██║  ██╗██║  ██║   ██║   ╚██████╔╝╚██████╔╝███████╗
    {trang}╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝"""
    print(Center.XCenter(logo))
    print(f'                        © Bản Quyền PL-TOOL - Auto Giftcode X-World')
    thanhngang(68)
    print(f'''{thanh}{luc}Admin{trang}: {vang}LONG
{thanh}{luc}Zalo{trang}: {do}0775097652
{thanh}{luc}Phiên bản{trang}: {vang}7.0 FAST
{thanh}{luc}Tool{trang}: {vang}PL-TOOL''')
    thanhngang(68)

def display_status():
    b = f"{wallet_balances['build']:,.2f}".replace(',', '.')
    w = f"{wallet_balances['world']:,.4f}"
    u = f"{wallet_balances['usdt']:,.6f}"
    
    print(f"""
    {trang}╔══════════════ TỔNG TÀI SẢN HIỆN CÓ ══════════════╗
    {trang}║ {luc}BUILD:{trang}                         {vang}{b:>14}{trang}    ║
    {trang}║ {luc}WORLD:{trang}                         {vang}{w:>14}{trang}    ║
    {trang}║ {luc}USDT :{trang}    {vang}{u:>35}{trang}    ║
    {trang}╚══════════════════════════════════════════════════╝""")
    
    print(f"{trang}    ╔═════════════════ THU HOẠCH MỚI ════════════════╗")
    for cur in ['build', 'world', 'usdt']:
        val = total_harvested[cur]
        fmt = f"{val:,.2f}" if cur != 'usdt' else f"{val:,.4f}"
        print(f"{trang}    ║ {luc}{cur.upper():<10}{trang}: {vang}{fmt:>34} {trang}║")
    print(f"{trang}    ╚════════════════════════════════════════════════╝")

def display_history():
    if not history_records:
        return
    print("\n                            Lịch sử nhập giftcode ")
    print(f"{trang}-------------------------------------------------------------------------------------")
    for record in history_records[-10:]:
        print(f"{luc}{record}{trang}")
    print(f"{trang}-------------------------------------------------------------------------------------")

def display_code_detail(data):
    val = float(data.get('value', 0))
    f_val = f"{val:,.0f}".replace(',', '.')
    
    created_ts = datetime.fromtimestamp(data.get('created_ts', 0)).strftime('%Y-%m-%d %H:%M:%S')
    expired_ts = datetime.fromtimestamp(data.get('expired_ts', 0)).strftime('%Y-%m-%d %H:%M:%S')
    
    only_new = "Người mới (1)" if data.get('only_new_user') == 1 else "Tất cả (0)"
    
    content = f"""
    {trang}╔══════════════════ CHI TIẾT MÃ CODE ══════════════════════╗
    {trang}║ {luc}👤 CHỦ CODE :{trang} {vang}{data.get('nickname', 'N/A'):<42}{trang} ║
    {trang}║ {luc}🆔 UID      :{trang} {vang}{str(data.get('uid', 'N/A')):<42}{trang} ║
    {trang}║ {luc}🎁 GIÁ TRỊ  :{trang} {vang}{f_val + ' ' + data.get('currency', '').upper():<42}{trang} ║
    {trang}║ {luc}👥 LƯỢT     :{trang} {vang}{str(data.get('progress', 0)) + ' / ' + str(data.get('user_cnt', 0)):<42}{trang} ║
    {trang}║ {luc}🔄 CÒN LẠI  :{trang} {vang}{str(int(data.get('user_cnt', 0)) - int(data.get('progress', 0))):<42}{trang} ║
    {trang}║ {luc}🆕 LOẠI     :{trang} {vang}{only_new:<42}{trang} ║
    {trang}║ {luc}📅 TẠO      :{trang} {vang}{created_ts:<42}{trang} ║
    {trang}║ {luc}⏳ HẾT HẠN  :{trang} {vang}{expired_ts:<42}{trang} ║
    {trang}║ {luc}📌 TIÊU ĐỀ  :{trang} {vang}{data.get('title', 'N/A'):<42}{trang} ║
    {trang}╚══════════════════════════════════════════════════════════╝"""
    
    print(content)

def check_code(acc, code):
    try:
        headers = {
            'User-Id': str(acc['id']),
            'User-Secret-Key': str(acc['key']),
            'Content-Type': 'application/json'
        }
        url = 'https://web3task.3games.io/v1/task/redcode/detail'
        r = requests.post(url, headers=headers, json={'code': code}, timeout=2)
        return r.json()
    except:
        return {'code': -1}

def exchange_code(acc, code):
    try:
        headers = {
            'User-Id': str(acc['id']),
            'User-Secret-Key': str(acc['key']),
            'Content-Type': 'application/json'
        }
        payload = {
            'code': code,
            'os_ver': 'pc',
            'platform': 'h5',
            'appname': 'app'
        }
        url = 'https://web3task.3games.io/v1/task/redcode/exchange'
        r = requests.post(url, headers=headers, json=payload, timeout=3)
        return r.json()
    except:
        return {}

def manage_accounts():
    while True:
        banner()
        accounts = load_accounts()
        print(f"{luc} DANH SÁCH TÀI KHOẢN ({len(accounts)}/10):{trang}")
        for i, acc in enumerate(accounts, 1):
            print(f" {trang}{i}. [{vang}{acc['id']}{trang}] - {luc}{acc['name']}{trang}")
            
        print(f"\n{vang} (t) Thêm | (x) Xóa | (n) Vào Canh Code: {trang}", end='')
        cmd = input().lower().strip()
        
        if cmd == 't':
            if len(accounts) >= 10:
                print(f"{do} [!] Tối đa 10 tài khoản!{trang}")
                time.sleep(1)
                continue
            
            print(f"{luc} [>] Nhập URL hoặc ID|Key: {trang}")
            inp = input().strip()
            u_id, u_key = None, None
            
            if 'http' in inp:
                try:
                    params = parse_qs(urlparse(inp).query)
                    u_id = params.get('userId', [None])[0]
                    u_key = params.get('secretKey', [None])[0]
                except:
                    pass
            elif '|' in inp:
                parts = inp.split('|')
                if len(parts) == 2:
                    u_id, u_key = parts
            
            if u_id and u_key:
                name = get_user_info(u_id, u_key)
                accounts.append({'id': u_id, 'key': u_key, 'name': name})
                save_accounts(accounts)
                print(f"{vang} [+] Đã thêm: {luc}{name}{trang}")
                time.sleep(1)
            else:
                print(f"{do} [!] Định dạng sai!{trang}")
                time.sleep(1)
                
        elif cmd == 'x':
            try:
                idx = int(input(f"{vang} [>] Nhập STT để xóa: {trang}")) - 1
                if 0 <= idx < len(accounts):
                    removed = accounts.pop(idx)
                    save_accounts(accounts)
                    print(f"{do} [-] Đã xóa: {luc}{removed['name']}{trang}")
                    time.sleep(1)
            except:
                pass
                
        elif cmd == 'n':
            if accounts:
                return accounts

def run_tool():
    accounts = manage_accounts()
    
    print(f"{luc}\n[*] Đang đồng bộ số dư tất cả tài khoản...{trang}")
    update_all_wallets(accounts)
    
    while True:
        try:
            banner()
            display_status()
            display_history()
            print(f"{trang}—————————————————————————————————————————————————————————————————")
            
            CODE = input(f"{vang}[>] NHẬP MÃ CODE: {luc}").strip()
            if not CODE: continue
            
            res = check_code(accounts[0], CODE)
            if res.get('code') == 0:
                data = res['data']
                display_code_detail(data)
                
                choice = input(f"{vang}[?] Bắt đầu canh mã này? (y/n): {luc}").lower()
                if choice != 'y': continue
                
                total = int(data['user_cnt'])
                if total <= 2:
                    thres = total
                else:
                    try:
                        thres = int(input(f"{vang}[>] Ngưỡng lượt trống để nhập: {luc}"))
                    except:
                        thres = 5
                        
                print(f"{xanh} [*] ĐANG CANH {len(accounts)} ACC... (Bấm Ctrl+C để dừng){trang}")
                
                while True:
                    try:
                        r = check_code(accounts[0], CODE)
                        if r.get('code') == -1:
                            print(f"{do}[!] Lỗi mạng, đang thử lại...              {trang}", end='\r')
                            time.sleep(1)
                            continue
                        
                        if r.get('code') != 0:
                            print(f"\n{do}[!] Mã không còn khả dụng (Code: {r.get('code')}){trang}")
                            time.sleep(2)
                            break
                            
                        cur_prog = int(r['data']['progress'])
                        empty = total - cur_prog
                        t = datetime.now().strftime('%H:%M:%S.%f')[:-3]
                        
                        print(f"{luc}[{t}] Lượt: {cur_prog}/{total} | Trống: {empty}      {trang}", end='\r')
                        
                        if empty <= thres:
                            print(f"\n{vang}[⚡] ĐẠT NGƯỠNG {thres}! TIẾN HÀNH NHẬP ĐỒNG LOẠT...{trang}")
                            
                            for idx, acc in enumerate(accounts, 1):
                                for i in range(10): # Spam 10 lần
                                    rx = exchange_code(acc, CODE)
                                    if rx.get('code') == 0:
                                        v = float(rx['data']['value'])
                                        cur = rx['data']['currency'].lower()
                                        
                                        total_harvested[cur] += v
                                        now_str = datetime.now().strftime('%d/%m/%Y /%H:%M:%S/')
                                        
                                        history_entry = f"{now_str} | [{idx}] {acc['id']} | {v} {cur.upper()} |"
                                        history_records.append(history_entry)
                                        
                                        print(f"{vang} [✓] {luc}{acc['name']}{vang}: +{v:,.0f} {cur.upper()} (Lần {i+1}){trang}")
                                        break # Thành công thì next acc
                                    elif rx.get('code') == 100306: # Đã nhập
                                        break
                                    elif rx.get('code') == 100305: # Hết lượt nhanh
                                        continue
                                    else:
                                        print(f"{do} [X] {luc}{acc['name']}{do}: Hết lượt nhanh quá!{trang}")
                                        break
                                        
                            print(f"{vang}[*] Cập nhật lại số dư ví...{trang}")
                            update_all_wallets(accounts)
                            break
                            
                        time.sleep(0.001)
                        
                    except KeyboardInterrupt:
                        raise
            else:
                print(f"{do} [!] Lỗi: {res.get('msg', 'Không xác định')}{trang}")
                time.sleep(2)
                
        except KeyboardInterrupt:
            print(f"\n{vang}[!] Đã dừng canh mã này.{trang}")
            time.sleep(1)

if __name__ == "__main__":
    try:
        run_tool()
    except KeyboardInterrupt:
        print(f"\n{do}[!] ĐÃ TẮT TOOL.{trang}")
        sys.exit()
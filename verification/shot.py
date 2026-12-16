import time,sys
from selenium import webdriver
from selenium.webdriver.common.by import By
opts=webdriver.ChromeOptions()
opts.add_argument('--headless=new')
opts.add_argument('--window-size=1600,1200')
with webdriver.Chrome(options=opts) as b:
    b.implicitly_wait(15)
    b.get('http://127.0.0.1:13000/login')
    b.execute_async_script("""const done=arguments[0];fetch('/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:'admin',password:'admin'})}).then(x=>done(x.status))""")
    b.get('http://127.0.0.1:13000/d/devops-exam/devops-exam?from=now-15m&to=now&refresh=15s&kiosk')
    time.sleep(18)
    print(b.find_element(By.TAG_NAME,'body').text[:600])
    b.save_screenshot('evidence/'+sys.argv[1]+'.png')


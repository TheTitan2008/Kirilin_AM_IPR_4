sr =["http://10.10.0.65:8080","http://10.10.0.66:8080"]

act   = []

from urllib.request import urlopen
from time import sleep
from wsgiref.simple_server import make_server
def ch():
    global act

    while(67):
        a = []

        for s in sr:
            try:
                with urlopen(s, timeout=2) as r:
                    if r.status == 200:
                        a.append(s)
            except Exception:
                pass

        act= a
        sleep(5)

i = 0

def dep():
    global i

    a = act

    if (not len(a)):
        return None
    s = a[i%len(a)]
    i+=1
    return s


def h(environ, start_response):
    s = dep()
    if s is None:
        start_response("503 god damn ipr", [])
        return [b"fuck off"]
    with urlopen(s, timeout=2) as r:
        data = r.read()
    start_response("200 OK", [])
    return [data]

from threading import Thread

Thread(target=ch, daemon=True).start()
make_server("0.0.0.0", 8000, h).serve_forever()

src=open("/home/wbic16/nova-phox/gateway.py").read()
def show(name, n=3000):
    i=src.find("def "+name)
    print("=====",name,"=====")
    print(src[i:i+n] if i>=0 else "NOT FOUND")
show("_key_mail", 1800)
show("_approval_mail", 1800)
show("giveaway_decide", 4500)

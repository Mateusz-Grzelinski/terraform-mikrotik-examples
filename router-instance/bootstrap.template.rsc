/system/identity set name="${system_identity}"

:put "Add new admin"
/user/add name="${mikrotik_admin_username}" group=full password="${mikrotik_admin_password}" comment="Admin AWS terraform account"
:put "Repeat setting password in case admin already exist"
/user/set ${mikrotik_admin_username} password="${mikrotik_admin_password}"
/user/ssh-keys/add user="${mikrotik_admin_username}" key="${mikrotik_admin_public_key_contents}" comment="Admin AWS terraform account"
# /user/add name=aws-read group=read password="123" comment="read-only AWS trerraform account"

:put "Show available ssh-keys"
/user/ssh-keys/print

:put "Disable default admin"
/user/set admin password="${mikrotik_admin_password}" comment="disabled by terraform"
/user/set admin disabled=yes


:put "Disable ssh bullshit defaults"
/ip/ssh/set strong-crypto=yes always-allow-password-login=no forwarding-enabled=no 

/ip/service disable telnet
/ip/service disable ftp
/ip/service disable www
/ip/service disable www-ssl
/ip/service disable api
/ip/service disable api-ssl
# critical, by default user with no password can login
# but useful for debugging
# /ip/service disable winbox 

:put "Disable winbox discovery"
/ip/neighbor/discovery-settings/set discover-interface-list=none

:put "Disable ipv6"
/ipv6/settings/set disable-ipv6=yes

# this is debug info if userdata fails...
:put "Print jobs"
/system/script/job/print 

# todo read while file, not first 32K
:if ([/file find name="startup-script.txt"] != "") do={
    :put "START reading file (first 32K): startup-script.txt"
    /file/read file=startup-script.txt chunk-size=32768
    :put "END reading file (first 32K): startup-script.txt"
}

:put "Print logs"
# /log/print

# we can not really wait in terraform and too fast calls to mikrotik fail
:delay 5s
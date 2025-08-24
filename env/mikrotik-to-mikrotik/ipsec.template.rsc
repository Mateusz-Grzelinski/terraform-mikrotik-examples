

/ip ipsec profile add dh-group=modp1024 dpd-interval=10s dpd-maximum-failures=3 enc-algorithm=aes-256,aes-128 lifetime=8h name=profile-aws-vpn

:put "Adding ipsec peer"
/ip ipsec peer add address=${peer_public_ip} exchange-mode=ike2 name=AWS-tunnel-1 profile=profile-aws-vpn

/ip ipsec proposal add auth-algorithms=sha256 enc-algorithms=aes-256-cbc,aes-128-cbc lifetime=1h name=ipsec-vpn-aws

/ip ipsec identity add peer=AWS-tunnel-1 secret=${peer_secret}

:put "Adding routing ipsec polies"
/ip ipsec policy add dst-address=${remote_cidr} peer=AWS-tunnel-1 proposal=ipsec-vpn-aws src-address=${local_cidr} tunnel=yes comment="site to site AWS"
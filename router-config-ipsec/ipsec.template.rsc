

/ip ipsec profile add dh-group=modp1024 dpd-interval=10s dpd-maximum-failures=3 enc-algorithm=aes-128 lifetime=8h name=profile-aws-vpn

:put "Adding ipsec peer"
/ip ipsec peer add address=${peer_public_ip_1} exchange-mode=ike2 name=AWS-tunnel-1 profile=profile-aws-vpn

/ip ipsec proposal add enc-algorithms=aes-128-cbc lifetime=1h name=ipsec-vpn-aws

/ip ipsec identity add peer=AWS-tunnel-1 secret=${peer_secret_1}

:put "Enable ipsec debug"
/system/logging/add topics=ipsec 

# todo create 169.254.148.144/30
:put "Create private tunnel addressation (no sure if needed)"
# /ip/address 169.254.148.144/30 on eth1
/ip/address/add interface=ether1 address=${tunnel1_inside_cird} comment="aws tunnel 1"

:put "Adding routing ipsec polies"
# /ip ipsec policy add dst-address=0.0.0.0/0 peer=AWS-tunnel-1 proposal=ipsec-vpn-aws src-address=0.0.0.0/0 tunnel=yes

# or src_address=169.254.148.144 and dst_address=169.254.148.142/30 (the ip pool)
# or src_address=office/24 and dst_address=aws_cird_block/16 (the ip pool)
# /ip ipsec policy add dst-address=${tunnel1_inside_address} peer=AWS-tunnel-1 proposal=ipsec-vpn-aws src-address=${tunnel1_inside_cird} tunnel=yes comment="tunnel 1 private communication"
/ip ipsec policy add dst-address=${tunnel1_inside_cird} peer=AWS-tunnel-1 proposal=ipsec-vpn-aws src-address=${tunnel1_inside_cird} tunnel=yes comment="tunnel 1 private communication"

# for static routing:
/ip ipsec policy add dst-address=${remote_vpc_cidr} peer=AWS-tunnel-1 proposal=ipsec-vpn-aws src-address=${local_network_to_propagate} tunnel=yes comment="static routing"

# /ip ipsec policy add src-address=YOUR.LOCAL.SUBNET/24 dst-address=AWS.VPC.SUBNET/16 tunnel=yes action=encrypt peer=aws-peer proposal=aws-proposal


#/routing/bgp/connection/add name="AWS S2S VPN" as=65000 router-id=169.254.148.144 remote.address=169.254.148.144 remote.as=64512 local.role=ebgp connect=yes listen=yes output.network=10.10.10.10/16
#/routing/bgp/connection/add name="AWS S2S VPN tunnel 1" as=${local_bgp_as} router-id=${tunnel1_inside_address}  remote.address=${tunnel1_inside_address} remote.as=${aws_tunnel1_bgp_as} local.role=ebgp connect=yes listen=yes output.network=${local_network_to_propagate}

# in non-cloud deployment remmeber to set nat
# /ip/firewall/nat/add chain=srcnat src-address= dst-address= action=accept place-before=0
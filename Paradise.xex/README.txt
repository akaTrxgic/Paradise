* Take Paradise.xex and Paradise folder, drop it on the root of your HDD

* Load the .xex via a module loader with a title launched

  COD4, WAW, BO1 and NX1: Project folder or single .gsc file
  MW2, MW3, BO2, Ghosts, AW, & BO3: File must be a .gscbin (compile w/ Xensik360 GUI)

* Files can be any name

Custom GSC Funcs:

WriteByte("address", "value");
WriteShort("address", "value");
WriteInt("address", "value");
WriteFloat("address", "value");
WriteString("address", "value");
ReadByte("address");
ReadShort("address");
ReadInt("address");
ReadFloat("address");
ReadString("address");
RPC("address", "arg1", "arg2", "arg3", "arg4", "arg5", "arg6", "arg7", "arg8" );

MW3 only:
addtestclient(name)

bans.json:
* If you want to have a set list of gamertags banned from being in your lobby, fill them out in the bans.json (not case specific)

ie
[
  {"name": "Player1Name", "xuid": "Player1XUID", "ip": "Player1IPv4"},
  {"name": "Player2Name", "xuid": "Player2XUID", "ip": "Player2IPv4"}
]
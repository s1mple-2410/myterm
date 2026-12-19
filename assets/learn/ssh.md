# ssh - log in to other machines from your terminal

ssh opens a terminal on another computer, over the network.
That could be a server, a raspberry pi or your own laptop.
Everything you type runs over there.

## connect

```sh
ssh user@192.168.1.20
ssh user@myserver.com
ssh -p 8022 user@192.168.1.30    # other port (termux uses 8022)
```

First time it asks "are you sure?". Type `yes`.
Type `exit` or press `Ctrl+D` to leave.

## keys instead of passwords

A key pair is two files. The private one stays with you.
The public one (`.pub`) goes to the server. Safer and no typing.

```sh
ssh-keygen -t ed25519 -C "my phone"
```

Just press Enter for the default place. A passphrase is a good idea.
Your keys are now in `~/.ssh/id_ed25519` and `~/.ssh/id_ed25519.pub`.
Never share the one without `.pub`.

## send your key to the server

```sh
ssh-copy-id user@192.168.1.20
```

Windows doesn't have `ssh-copy-id`. This does the same:

```powershell
$key = Get-Content $HOME\.ssh\id_ed25519.pub
$cmd = "mkdir -p ~/.ssh; echo '$key' >> ~/.ssh/authorized_keys"
ssh user@192.168.1.20 $cmd
```

Now `ssh user@192.168.1.20` logs in without a password.

## short names with ~/.ssh/config

Tired of typing the full thing? Make `~/.ssh/config`:

```
Host pi
    HostName 192.168.1.20
    User pi

Host phone
    HostName 192.168.1.30
    Port 8022
```

Now it's just `ssh pi` or `ssh phone`.

## copy files over ssh

```sh
scp photo.jpg pi:~/pictures/       # send a file
scp pi:~/logs/app.log .            # get a file
scp -r my-site pi:~/               # send a whole folder
```

`scp` uses the same names from your config.

## let others log in to this device

myterm has a helper for that:

```sh
sshserver
```

It starts the ssh server and shows the address and port to use.
On Termux the user name doesn't matter much, the port is 8022,
and you need a password set with `passwd` or a key added.
Only do this on networks you trust.

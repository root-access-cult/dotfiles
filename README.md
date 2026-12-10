# Universal dotfiles setup

Run:

```sh
./bootstrap.sh
./setup-node.sh
```

`bootstrap.sh` only creates symlinks and local ignored files. `setup-node.sh` asks for the role and any environment-specific values and writes them to `~/.env.local`.

Supported roles:

- `workstation`
- `controller`
- `compute`
- `probe`
- `lab`

All cluster aliases, hosts, users, IP addresses, DNS targets, snapshot targets and remote commands are local configuration. The repository contains no required machine name or network address.

Optional SSH peers use:

```text
name=host,user
```

Separate multiple peers with spaces.

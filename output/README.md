# age

> Fork of [dariogriffo/age-debian](https://github.com/dariogriffo/age-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Simple, modern and secure file encryption.**

```sh
age-keygen -o key.txt                       # post-quantum key pair
age-keygen -y key.txt                       # print its public key
age -r age1pq1... -o file.age file          # encrypt to a recipient
age -R ~/.ssh/id_ed25519.pub -a < f > f.age # to an SSH key, ASCII armored
age -p -o file.age file                     # with a passphrase
age -d -i key.txt file.age > file           # decrypt
age-inspect file.age                        # header info, no key needed
```

`age-keygen` generates post-quantum hybrid (ML-KEM-768 + X25519) keys by
default since 1.4.0 (`-pq=false` for classic X25519), and `age` warns on
legacy keys: see https://age-encryption.org/pq-warning

Included: age, age-keygen, age-inspect and upstream's plugins
age-plugin-pq, age-plugin-tag, age-plugin-tagpq and age-plugin-batchpass
(`man age-plugin-batchpass`), unmodified from upstream's release so they
match its published .proof files. Other plugins are found on `$PATH`.
This package upgrades the older `age` from the Debian and Ubuntu archives
in place.

**[Upstream project](https://github.com/FiloSottile/age)**

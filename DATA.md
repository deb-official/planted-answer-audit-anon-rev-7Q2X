# Raw-data archive

The archive is hosted on a separate record whose creators are listed as "Anonymous Authors".

- Download: [`study-data-v0.2.2.tar.zst`](https://zenodo.org/records/25859836/files/study-data-v0.2.2.tar.zst?download=1)
- Save the downloaded file as: `study-data.tar.zst`
- Compressed size: 1,398,515,802 bytes (1.30 GiB)
- Uncompressed data: 9,464,238,080 bytes (8.81 GiB)
- SHA-256: `e679c2b0f138033f705927d2a42a5b298b61bbcf5fc0b1ff0ec5e2ddff886640`

After downloading it as `study-data.tar.zst`, verify the hash, extract it at the repository root and run:

```bash
zstd -dc study-data.tar.zst | tar -x
python3 -I reproduce.py --manifest
```

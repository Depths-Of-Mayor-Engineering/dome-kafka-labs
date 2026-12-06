# Docker

 __If you have docker already installed, check its allocated memory - it should be more than `9GB`__

```bash
      docker info --format '{{.MemTotal}}' | awk '{printf "%.1f GB\n", $1/1024/1024/1024}'
```

- __If not more than __`9GB`__, [see](#DOME-specific-notes)__


---


Install Docker by following the official guide for your OS:
https://docs.docker.com/get-started/get-docker/


## DOME-specific notes

- Give Docker at least 10 GB of memory. On Docker Desktop: Settings → Resources.
- Make sure the Docker daemon is running before `make up`. `docker info` should work without errors.

# Docker container snapshot script

> **This is not a database backup.** `docker commit` and `docker export` save the container's file system while Oracle is running, so database files can be captured in an inconsistent state, and data kept in a Docker volume is not included at all. Use RMAN for database backups (see `docker_volume_fix_and_rman_steps.md`). Use this script only to keep a copy of the container's setup, for example before recreating it.

## Script

Save as `snapshot.sh`:

```bash
#!/bin/bash

CONTAINER_NAME="oracle_cyclon_container"
SNAPSHOT_IMAGE="cyclon_snapshot_image"
SNAPSHOT_TAR="cyclon_snapshot.tar"

# Step 1: save the container as an image
if docker commit "$CONTAINER_NAME" "$SNAPSHOT_IMAGE"; then
    echo "Snapshot image created: $SNAPSHOT_IMAGE"
else
    echo "Failed to create the snapshot image." >&2
    exit 1
fi

# Step 2: export the container file system to a tar file
if docker export -o "$SNAPSHOT_TAR" "$CONTAINER_NAME"; then
    echo "Container file system exported: $SNAPSHOT_TAR"
else
    echo "Failed to export the container file system." >&2
    exit 1
fi

echo "Snapshot completed."
```

## Run it

```bash
chmod +x snapshot.sh
./snapshot.sh
```

## What the commands do

- `docker commit` creates a new image from the current state of the container.
- `docker export` writes the container's file system to a tar file.
- The script stops with an error message if either command fails.

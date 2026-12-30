# SonosRB

A web player and CLI for the Sonos speakers on your network.

## Web player

Play the music files on this computer through your speakers:

```
bundle install
bin/sonos_rb_web --music ~/Music
```

Then open http://localhost:4567. MP3, M4A, FLAC, WAV, OGG and WMA files are supported.

| Option | Purpose |
| --- | --- |
| `--music DIR` | Folder containing your music (default: `~/Music`) |
| `--port PORT` | Port to listen on (default: `4567`) |
| `--speaker IP` | Address of any one speaker, for networks where discovery finds nothing |

The speakers stream the files from this computer, so keep it awake and allow incoming connections if your
firewall asks. There is no login: anyone on your network can open the player and stream the music in that folder.

Playing a song or album replaces the speaker's current queue.

## Build and run with Docker

```
docker build -t sonos_rb .
docker run -it --net=host sonos_rb
```

`--net=host` is required so the container can access your local network for Sonos device discovery.

To run the web player instead (Linux hosts):

```
docker run -it --net=host -v ~/Music:/music:ro --entrypoint ruby sonos_rb bin/sonos_rb_web --music /music
```

## Running the CLI locally

```
bundle install
ruby bin/sonos_rb
```

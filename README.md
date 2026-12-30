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
| `--desktop-audio` | Offer this Linux desktop's sound as a source (see below) |
| `--speaker IP` | Address of any one speaker, for networks where discovery finds nothing |

The speakers stream the files from this computer, so keep it awake and allow incoming connections if your
firewall asks (see below). There is no login: anyone on your network can open the player and stream the music in that folder.

Playing a song or album replaces the speaker's current queue.

### Firewall

The speakers connect back to this computer on port 4567: TCP to fetch the audio, and UDP to answer the search for
speakers. There's no need to turn the firewall off; allow that port from your own network instead. For example, if your
addresses start with `192.168.0`:

```
# Ubuntu, Debian and others using ufw
sudo ufw allow from 192.168.0.0/24 to any port 4567

# Fedora and others using firewalld
sudo firewall-cmd --permanent --add-port=4567/tcp --add-port=4567/udp && sudo firewall-cmd --reload
```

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

### Playing desktop audio (Linux only)

Play whatever the desktop is playing, such as a browser tab. The container must run on that desktop, as your own user:

```
docker run -it --rm --net=host --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e PULSE_SERVER=unix:/tmp/pulse.sock \
  -v "$XDG_RUNTIME_DIR/pulse/native:/tmp/pulse.sock" \
  -v ~/Music:/music:ro \
  --entrypoint ruby sonos_rb bin/sonos_rb_web --music /music --desktop-audio
```

1. In your desktop's sound settings (or `pavucontrol`), send the browser, or everything, to the output named "Sonos".
2. Press "Play desktop audio" in the web player.

Works with PipeWire (through `pipewire-pulse`) and PulseAudio. The speakers buffer the stream, so expect a delay of a few
seconds; video will be out of sync. On SELinux systems such as Fedora, add `--security-opt label=disable`.

Without Docker, install `ffmpeg` and `pactl` and run `bin/sonos_rb_web --desktop-audio`.

## Running the CLI locally

```
bundle install
ruby bin/sonos_rb
```

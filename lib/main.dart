import 'dart:io';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audio_session/audio_session.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Media Player',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const MediaPlayer(),
    );
  }
}

class MediaPlayer extends StatefulWidget {
  const MediaPlayer({super.key});

  @override
  State<MediaPlayer> createState() => _MediaPlayerState();
}

class PlayerScreen extends StatefulWidget {
  final AudioPlayer audioPlayer;
  final List<String> songPaths;
  final List<String> songNames;
  final int initalIndex;
  final Function(int) onIndexChanged;

  const PlayerScreen({
    required this.audioPlayer,
    required this.songPaths,
    required this.songNames,
    required this.initalIndex,
    required this.onIndexChanged,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late int currentIndex;
  bool isPlaying = false;
  Duration duration = Duration.zero;
  Duration position = Duration.zero;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initalIndex;

    widget.audioPlayer.playerStateStream.listen((state) {
      setState(() {
        isPlaying = state.playing;
      });
    });
    widget.audioPlayer.durationStream.listen((d) {
      setState(() {
        duration = d ?? Duration.zero;
      });
    });
    widget.audioPlayer.positionStream.listen((p) {
      setState(() {
        position = p;
      });
    });
  }

  void _playNext() {
    if (currentIndex < widget.songPaths.length - 1) {
      currentIndex++;
      widget.onIndexChanged(currentIndex);
    }
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final h = twoDigits(d.inHours);
    final m = twoDigits(d.inMinutes.remainder(60));
    final s = twoDigits(d.inSeconds.remainder(60));
    return d.inHours > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = duration.inMilliseconds == 0
        ? 0.0
        : position.inMilliseconds / duration.inMilliseconds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade600,
              Colors.teal.shade700,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 80),

            Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.orange.shade300,
                        Colors.deepOrange.shade100,
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.music_note,
                      size: 120,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    widget.songNames[currentIndex],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Indie Rock ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white.withOpacity(0.3),
                      thumbColor: Colors.white,
                      overlayColor: Colors.white.withOpacity(0.3),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: progress.clamp(0.0, 1.0),
                      onChanged: (value) async {
                        final newPosition = duration * value;
                        await widget.audioPlayer.seek(newPosition);
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatTime(position),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      Text(
                        _formatTime(duration),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous),
                    iconSize: 32,
                    color: Colors.white,
                    onPressed: currentIndex > 0
                        ? () {
                            currentIndex--;
                            widget.onIndexChanged(currentIndex);
                          }
                        : null,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      onPressed: () async {
                        if (isPlaying) {
                          await widget.audioPlayer.pause();
                        } else {
                          await widget.audioPlayer.play();
                        }
                      },
                      backgroundColor: Colors.white,
                      child: Icon(
                        isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.blue.shade700,
                        size: 32,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next),
                    iconSize: 32,
                    color: Colors.white,
                    onPressed: currentIndex < widget.songPaths.length - 1
                        ? _playNext
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            Container(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.repeat),
                    color: Colors.white.withOpacity(0.6),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.playlist_play),
                    color: Colors.white.withOpacity(0.6),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up),
                    color: Colors.white.withOpacity(0.6),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    color: Colors.white.withOpacity(0.6),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaPlayerState extends State<MediaPlayer> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool isPlaying = false;
  String currentSource = '';
  Duration duration = Duration.zero;
  Duration position = Duration.zero;
  List<String> songPaths = [];
  List<String> songNames = [];
  int currentIndex = 0;

  final String urlAudio =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

  @override
  void initState() {
    super.initState();

    _setupAudioSession();

    _audioPlayer.playerStateStream.listen((state) {
      setState(() {
        isPlaying = state.playing;
      });
    });
    _audioPlayer.durationStream.listen((newDuration) {
      setState(() {
        duration = newDuration ?? Duration.zero;
      });
    });
    _audioPlayer.positionStream.listen((newPosition) {
      setState(() {
        position = newPosition;
      });
    });

    _audioPlayer.playbackEventStream.listen((event) {
      if (event.processingState == ProcessingState.completed) {
        _playNextSong();
      }
    });
  }

  Future<void> _setupAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(AudioSessionConfiguration.music());
  }

  Future<void> _playLocal() async {
    try {
      currentSource = 'local';
      await _audioPlayer.setAsset('assets/doremon.mp3');
      await _audioPlayer.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _playUrl() async {
    try {
      currentSource = 'url';
      await _audioPlayer.setUrl(urlAudio);
      await _audioPlayer.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _pause() async {
    await _audioPlayer.pause();
  }

  Future<void> _resume() async {
    await _audioPlayer.play();
  }

  Future<void> _stop() async {
    await _audioPlayer.stop();
    setState(() {
      position = Duration.zero;
    });
  }

  Future<void> _playSong(String songPath) async {
    try {
      await _audioPlayer.setFilePath(songPath);
      await _audioPlayer.play();
      setState(() {
        currentSource = 'device';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error playing song: $e')));
      }
    }
  }

  void _playNextSong() {
    if (songPaths.isEmpty) return;

    currentIndex++;
    if (currentIndex >= songPaths.length) {
      currentIndex = 0;
    }

    setState(() {});
    _playSong(songPaths[currentIndex]);
  }

  Future<List<String>> _getAudioFilesFromDevice() async {
    try {
      await Permission.storage.request();

      List<String> audioFiles = [];
      final audioExtensions = ['.mp3', '.m4a', '.wav', '.flac', '.ogg', '.aac'];

      final directories = [
        '/storage/emulated/0',
        '/storage/emulated/0/Music',
        '/storage/emulated/0/Download',
        '/storage/emulated/0/Downloads',
        '/storage/emulated/0/Documents',
        '/storage/emulated/0/DCIM',
        '/storage/emulated/0/Pictures',
        '/sdcard',
        '/sdcard/Music',
      ];

      for (String dirPath in directories) {
        try {
          final dir = Directory(dirPath);

          if (await dir.exists()) {
            try {
              final items = await dir.list(recursive: false).toList();

              for (var item in items) {
                if (item is File) {
                  final path = item.path.toLowerCase();
                  if (audioExtensions.any((ext) => path.endsWith(ext))) {
                    audioFiles.add(item.path);
                  }
                }
              }
            } catch (e) {}
          }
        } catch (e) {}
      }
      return audioFiles;
    } catch (e) {
      return [];
    }
  }

  Future<void> _pickSongsFromDevice() async {
    try {
      await Permission.storage.request();
      await Future.delayed(const Duration(milliseconds: 500));

      final files = await _getAudioFilesFromDevice();

      if (files.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No audio files found. Add MP3 files to Music or Download folder.',
              ),
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      setState(() {
        songPaths = files;
        songNames = files.map((path) => path.split('/').last).toList();
        currentIndex = 0;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Loaded ${songPaths.length} songs'),
            duration: const Duration(seconds: 2),
          ),
        );

        await _playSong(songPaths[0]);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlayerScreen(
              audioPlayer: _audioPlayer,
              songPaths: songPaths,
              songNames: songNames,
              initalIndex: currentIndex,
              onIndexChanged: (newIndex) async {
                currentIndex = newIndex;
                await _playSong(songPaths[newIndex]);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));

    if (d.inHours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = duration.inMilliseconds == 0
        ? 0.0
        : position.inMilliseconds / duration.inMilliseconds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Music Player'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade400,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade400, Colors.grey[100]!],
          ),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              child: Text(
                currentSource == 'device' && songPaths.isNotEmpty
                    ? 'Now Playing: ${songNames.isNotEmpty ? songNames[currentIndex] : "..."}'
                    : currentSource == 'local'
                    ? 'Playing: Local File'
                    : currentSource == 'url'
                    ? 'Playing: URL Audio'
                    : 'Select a song to play',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: (value) async {
                final newPosition = duration * value;
                await _audioPlayer.seek(newPosition);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatTime(position),
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    _formatTime(duration),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _playLocal,
                  icon: const Icon(Icons.music_note, size: 18),
                  label: const Text('Local'),
                ),
                ElevatedButton.icon(
                  onPressed: _playUrl,
                  icon: const Icon(Icons.link, size: 18),
                  label: const Text('URL'),
                ),
                ElevatedButton.icon(
                  onPressed: _pickSongsFromDevice,
                  icon: const Icon(Icons.audio_file, size: 18),
                  label: const Text('Load Songs'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  iconSize: 32,
                  icon: const Icon(Icons.stop),
                  onPressed: _stop,
                ),
                IconButton(
                  iconSize: 32,
                  icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: () {
                    if (isPlaying) {
                      _pause();
                    } else {
                      _resume();
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 8),
            const Divider(),

            Expanded(
              child: songPaths.isEmpty
                  ? const Center(
                      child: Text('Click "Load Songs" to load audio files'),
                    )
                  : ListView.builder(
                      itemCount: songPaths.length,
                      itemBuilder: (context, index) => ListTile(
                        leading: const Icon(Icons.music_note, size: 24),
                        title: Text(
                          songNames[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                currentIndex == index &&
                                    currentSource == 'device'
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color:
                                currentIndex == index &&
                                    currentSource == 'device'
                                ? Colors.blue
                                : Colors.black,
                          ),
                        ),
                        trailing:
                            currentIndex == index && currentSource == 'device'
                            ? const Icon(Icons.play_arrow, color: Colors.blue)
                            : null,
                        selected:
                            currentIndex == index && currentSource == 'device',
                        selectedTileColor: Colors.blue.withOpacity(0.1),
                        onTap: () {
                          currentIndex = index;
                          _playSong(songPaths[index]);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

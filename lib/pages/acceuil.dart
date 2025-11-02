import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:muslim/pages/lecteur.dart';

import 'dart:io';

class AcceuilPage extends StatefulWidget {
  const AcceuilPage({super.key});

  @override
  State<AcceuilPage> createState() => _AcceuilPageState();
}

class _AcceuilPageState extends State<AcceuilPage> {
  final TextEditingController _channelIdController = TextEditingController();
  final String apiKey = 'AIzaSyC71okNaO7XZ2mGk1XoUDibzst9sXZtE1A';
  List<Map<String, dynamic>> videos = [];
  bool isLoading = false;

  // Fonction pour récupérer les vidéos
  Future<void> fetchYoutubeVideos(String channelId) async {
    setState(() => isLoading = true);

    final url =
        'https://www.googleapis.com/youtube/v3/search?part=snippet&channelId=$channelId&maxResults=10&order=date&type=video&key=$apiKey';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List items = data['items'];
      setState(() {
        videos = items.map((item) {
          return {
            'title': item['snippet']['title'],
            'thumbnail': item['snippet']['thumbnails']['high']['url'],
            'videoId': item['id']['videoId'],
          };
        }).toList();
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors du chargement des vidéos')),
        );
      }
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  // Télécharger une vidéo localement
  Future<void> downloadVideo(String videoId, String title) async {
    final yt = YoutubeExplode();
    final manifest = await yt.videos.streamsClient.getManifest(videoId);
    final streamInfo = manifest.muxed.bestQuality;
    final stream = yt.videos.streamsClient.get(streamInfo);

    final dir = await getApplicationDocumentsDirectory();
    final sanitizedTitle = title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final file = File('${dir.path}/$sanitizedTitle.mp4');
    final fileStream = file.openWrite();

    await stream.pipe(fileStream);
    await fileStream.flush();
    await fileStream.close();

    yt.close();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Vidéo téléchargée : $sanitizedTitle')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📺 Accueil'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Champ pour saisir l’ID de la chaîne
            TextField(
              controller: _channelIdController,
              decoration: InputDecoration(
                labelText: 'Entrez l’ID de votre chaîne YouTube',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    final id = _channelIdController.text.trim();
                    if (id.isNotEmpty) {
                      fetchYoutubeVideos(id);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 5),

            // Si les vidéos sont en cours de chargement
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (videos.isEmpty)
              const Expanded(child: Center(child: Text('Aucune vidéo chargée')))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: videos.length,
                  itemBuilder: (context, index) {
                    final video = videos[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: ListTile(
                        leading: Image.network(video['thumbnail']),
                        title: Text(video['title']),
                        subtitle: Row(
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Lire'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => VideoPlayerOnlinePage(
                                      videoId: video['videoId'],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(width: 5),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.download),
                              label: const Text('Télécharger'),
                              onPressed: () {
                                downloadVideo(video['videoId'], video['title']);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

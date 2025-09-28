import 'package:flutter/material.dart';

enum FileViewType {
  myFiles,
  recent,
  images,
  documents,
  videos,
  starred,
  sharedWithMe,
  trash,
}

extension FileViewTypeExtension on FileViewType {
  String get displayName {
    switch (this) {
      case FileViewType.myFiles:
        return 'My Files';
      case FileViewType.recent:
        return 'Recent';
      case FileViewType.images:
        return 'Images';
      case FileViewType.documents:
        return 'Documents';
      case FileViewType.videos:
        return 'Videos';
      case FileViewType.starred:
        return 'Starred';
      case FileViewType.sharedWithMe:
        return 'Shared with me';
      case FileViewType.trash:
        return 'Trash';
    }
  }

  IconData get icon {
    switch (this) {
      case FileViewType.myFiles:
        return Icons.folder;
      case FileViewType.recent:
        return Icons.access_time;
      case FileViewType.images:
        return Icons.image;
      case FileViewType.documents:
        return Icons.description;
      case FileViewType.videos:
        return Icons.video_library;
      case FileViewType.starred:
        return Icons.star;
      case FileViewType.sharedWithMe:
        return Icons.people;
      case FileViewType.trash:
        return Icons.delete;
    }
  }
}
import 'package:chat_app/apresentacao/utilitarios/formatador_tamanho.dart';
import 'package:flutter/material.dart';

IconData obtenhaIconeArquivo(String nome) {
  return switch (obtenhaExtensao(nome)) {
    'PDF' => Icons.picture_as_pdf_rounded,
    'JPG' ||
    'JPEG' ||
    'PNG' ||
    'GIF' ||
    'WEBP' ||
    'HEIC' => Icons.image_rounded,
    'MP4' || 'MOV' || 'MKV' || 'AVI' => Icons.movie_rounded,
    'MP3' || 'WAV' || 'OGG' || 'M4A' => Icons.audiotrack_rounded,
    'ZIP' || 'RAR' || '7Z' => Icons.folder_zip_rounded,
    'XLS' || 'XLSX' || 'CSV' => Icons.table_chart_rounded,
    'DOC' || 'DOCX' || 'TXT' => Icons.description_rounded,
    _ => Icons.insert_drive_file_rounded,
  };
}

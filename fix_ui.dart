import 'dart:io';

void main() {
  final directory = Directory('lib');
  if (!directory.existsSync()) {
    // ignore: avoid_print
    print('Run this from the project root.');
    return;
  }

  int filesChanged = 0;
  int linesModified = 0;

  for (final entity in directory.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      final originalContent = entity.readAsStringSync();
      var newContent = originalContent;

      // Typography
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*(2[8-9]|[3-9]\d)[^)]*\)'), (match) => 'Theme.of(context).textTheme.headlineLarge');
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*(2[2-7])[^)]*\)'), (match) => 'Theme.of(context).textTheme.headlineMedium');
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*(1[8-9]|2[0-1])[^)]*\)'), (match) => 'Theme.of(context).textTheme.titleLarge');
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*16[^)]*fontWeight:\s*FontWeight\.(w[6-9]00|bold)[^)]*\)'), (match) => 'Theme.of(context).textTheme.titleMedium');
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*16[^)]*\)'), (match) => 'Theme.of(context).textTheme.bodyLarge');
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*14[^)]*\)'), (match) => 'Theme.of(context).textTheme.bodyMedium');
      newContent = newContent.replaceAllMapped(RegExp(r'TextStyle\([^)]*fontSize:\s*(1[0-2])[^)]*\)'), (match) => 'Theme.of(context).textTheme.bodySmall');

      // Colors
      newContent = newContent.replaceAll('Color(0xFF0066CC)', 'AppColors.primary');
      newContent = newContent.replaceAll('Colors.blue', 'AppColors.primary');
      newContent = newContent.replaceAll('Colors.white', 'AppColors.surface');
      newContent = newContent.replaceAll('Colors.black', 'AppColors.textPrimary');

      // RTL Fixes
      newContent = newContent.replaceAllMapped(RegExp(r'EdgeInsets\.only\(\s*left:\s*([^,)]+)\)'), (m) => 'EdgeInsetsDirectional.only(start: ${m[1]})');
      newContent = newContent.replaceAllMapped(RegExp(r'EdgeInsets\.only\(\s*right:\s*([^,)]+)\)'), (m) => 'EdgeInsetsDirectional.only(end: ${m[1]})');
      newContent = newContent.replaceAllMapped(RegExp(r'EdgeInsets\.only\(\s*left:\s*([^,]+),\s*right:\s*([^,)]+)\)'), (m) => 'EdgeInsetsDirectional.only(start: ${m[1]}, end: ${m[2]})');
      newContent = newContent.replaceAll('TextAlign.left', 'TextAlign.start');
      newContent = newContent.replaceAll('TextAlign.right', 'TextAlign.end');
      newContent = newContent.replaceAll('Alignment.centerLeft', 'AlignmentDirectional.centerStart');
      newContent = newContent.replaceAll('Alignment.centerRight', 'AlignmentDirectional.centerEnd');
      newContent = newContent.replaceAll('Alignment.topLeft', 'AlignmentDirectional.topStart');
      newContent = newContent.replaceAll('Alignment.topRight', 'AlignmentDirectional.topEnd');
      newContent = newContent.replaceAll('Alignment.bottomLeft', 'AlignmentDirectional.bottomStart');
      newContent = newContent.replaceAll('Alignment.bottomRight', 'AlignmentDirectional.bottomEnd');
      newContent = newContent.replaceAll('Icons.arrow_back', 'Icons.arrow_back_ios_new');
      newContent = newContent.replaceAll('Icons.arrow_forward', 'Icons.arrow_forward_ios');
      
      // Positioned
      newContent = newContent.replaceAllMapped(RegExp(r'Positioned\(\s*left:\s*([^,)]+)'), (m) => 'Positioned.directional(textDirection: Directionality.of(context), start: ${m[1]}');
      newContent = newContent.replaceAllMapped(RegExp(r'Positioned\(\s*right:\s*([^,)]+)'), (m) => 'Positioned.directional(textDirection: Directionality.of(context), end: ${m[1]}');

      if (newContent != originalContent) {
        entity.writeAsStringSync(newContent);
        filesChanged++;
        linesModified++;
        // ignore: avoid_print
        print('Updated: ${entity.path}');
      }
    }
  }

  // ignore: avoid_print
  print('Done! Updated $filesChanged files (total lines: $linesModified).');
}

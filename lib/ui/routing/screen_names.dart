/// Analytics screen names by route path (stable even if paths change shape).
String screenNameFor(String path) => switch (path) {
      '/' => 'home',
      '/play' => 'game',
      '/daily' => 'daily',
      '/daily/play' => 'daily_game',
      '/birdbook' => 'birdbook',
      '/wardrobe' => 'wardrobe',
      '/settings' => 'settings',
      '/settings/how-to-play' => 'how_to_play',
      '/store' => 'store',
      _ when path.startsWith('/birdbook/') => 'species',
      _ => 'other',
    };

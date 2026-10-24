/// Curated Spider-Man Multiverse Action & Intel Photo Presets.
/// These can be randomly attached or chosen by users as evidence for their active spot.
class SpideyRandomPhotos {
  static const List<Map<String, String>> presets = [
    {
      'title': 'QUEENS ROOFTOP VIGIL',
      'headline': 'Spider-Man spotted keeping watch over Queens rooftops!',
      'url':
          'https://images.unsplash.com/photo-1635863138275-d9b33299680b?auto=format&fit=crop&w=1000&q=80',
    },
    {
      'title': 'IRON SPIDER RECON',
      'headline': 'Iron Spider ocular HUD telemetry scanning city sector!',
      'url':
          'https://images.unsplash.com/photo-1604200213928-ba3cf4fc8436?auto=format&fit=crop&w=1000&q=80',
    },
    {
      'title': 'MULTIVERSE WEB-SWING',
      'headline': 'Allies confirmed dimensional web-slinger swinging past grid!',
      'url':
          'https://images.unsplash.com/photo-1612036782180-6f0b6cd846fe?auto=format&fit=crop&w=1000&q=80',
    },
    {
      'title': 'MIDTOWN SHADOW STALKER',
      'headline': 'Spider-Man vaulted past water tower before vanishing into shadows!',
      'url':
          'https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&w=1000&q=80',
    },
    {
      'title': 'SPIDEY SENSE HIGH ALERT',
      'headline': 'Hero intercepted criminal syndicate before disappearing into fog!',
      'url':
          'https://images.unsplash.com/photo-1578632767115-351597cf2477?auto=format&fit=crop&w=1000&q=80',
    },
    {
      'title': 'DAILY BUGLE FRONTPAGE SCOOP',
      'headline': 'Heroic wall-crawler saves school bus on Manhattan bridge!',
      'url':
          'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=1000&q=80',
    },
  ];

  static Map<String, String> getRandomPreset() {
    final index =
        DateTime.now().millisecondsSinceEpoch % presets.length;
    return presets[index];
  }
}

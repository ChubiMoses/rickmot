/// Temporary preview model for Milestone 2 static UI.
/// Replaced with the API-backed Character model in Milestone 3.
class MockCharacter {
  const MockCharacter({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.gender,
    required this.origin,
    required this.location,
    required this.imageUrl,
    required this.episodeCount,
  });

  final int id;
  final String name;
  final String status;
  final String species;
  final String gender;
  final String origin;
  final String location;
  final String imageUrl;
  final int episodeCount;

  static const List<MockCharacter> samples = [
    MockCharacter(
      id: 1,
      name: 'Rick Sanchez',
      status: 'Alive',
      species: 'Human',
      gender: 'Male',
      origin: 'Earth (C-137)',
      location: 'Citadel of Ricks',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
      episodeCount: 51,
    ),
    MockCharacter(
      id: 2,
      name: 'Morty Smith',
      status: 'Alive',
      species: 'Human',
      gender: 'Male',
      origin: 'unknown',
      location: 'Citadel of Ricks',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/2.jpeg',
      episodeCount: 51,
    ),
    MockCharacter(
      id: 3,
      name: 'Summer Smith',
      status: 'Alive',
      species: 'Human',
      gender: 'Female',
      origin: 'Earth (Replacement Dimension)',
      location: 'Earth (Replacement Dimension)',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/3.jpeg',
      episodeCount: 42,
    ),
    MockCharacter(
      id: 4,
      name: 'Beth Smith',
      status: 'Alive',
      species: 'Human',
      gender: 'Female',
      origin: 'Earth (Replacement Dimension)',
      location: 'Earth (Replacement Dimension)',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/4.jpeg',
      episodeCount: 42,
    ),
    MockCharacter(
      id: 47,
      name: 'Birdperson',
      status: 'Dead',
      species: 'Alien',
      gender: 'Male',
      origin: 'Bird World',
      location: 'Planet Squanch',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/47.jpeg',
      episodeCount: 7,
    ),
    MockCharacter(
      id: 109,
      name: 'Duck With Muscles',
      status: 'unknown',
      species: 'Mythological Creature',
      gender: 'Male',
      origin: 'unknown',
      location: 'Earth (Replacement Dimension)',
      imageUrl: 'https://rickandmortyapi.com/api/character/avatar/109.jpeg',
      episodeCount: 1,
    ),
  ];
}

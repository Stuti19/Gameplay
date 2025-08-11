import gplay from 'google-play-scraper';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const categories = {
  'POPULAR': [
    'com.miHoYo.GenshinImpact',
    'com.tencent.ig',
    'com.activision.callofduty.shooter',
    'com.mobile.legends'
  ],
  'ACTION_GAMES': [
    'com.axlebolt.standoff2',
    'com.madbox.sniper',
    'com.madfingergames.deadtrigger2',
    'com.nekki.shadowfight3'
  ],
  'ARCADE_GAMES': [
    'com.king.candycrushsaga',
    'com.kiloo.subwaysurf',
    'com.imangi.templerun2',
    'com.halfbrick.fruitninja'
  ],
  'ROLE_PLAYING_GAMES': [
    'com.square_enix.android_googleplay.FFBEWW',
    'com.dena.a12026418',
    'com.epicgames.fortnite',
    'com.supercell.brawlstars'
  ],
  'SPORTS_GAMES': [
    'com.ea.gp.fifamobile',
    'com.miniclip.eightballpool',
    'com.firsttouchgames.dls7',
    'com.creativemobile.dr2'
  ]
};

async function fetchGameData(packageName) {
    return new Promise((resolve) => {
        gplay.app({
            appId: packageName,
            lang: 'en',
            country: 'us'
        }).then(data => {
            resolve({
                title: data.title,
                packageName: packageName,
                imageUrl: data.icon,
                videoUrl: data.video,
                screenshots: data.screenshots || [],
                description: data.summary || data.description,
                rating: data.score,
                genre: data.genreId,
                developer: data.developer,
                installs: data.installs
            });
        }).catch(err => {
            console.error(`Error fetching ${packageName}:`, err.message);
            resolve(null);
        });
    });
}

async function main() {
    const gameData = {};
    
    for (const [category, games] of Object.entries(categories)) {
        console.log(`\nFetching ${category} games...`);
        gameData[category] = [];
        
        // Use Promise.all to fetch games in parallel
        const results = await Promise.all(
            games.map(pkg => fetchGameData(pkg))
        );
        
        // Filter out null results and add successful ones
        gameData[category] = results.filter(data => data !== null);
        
        // Log progress
        console.log(`✓ Found ${gameData[category].length} games in ${category}`);
    }

    // Ensure assets directory exists
    const assetsDir = path.join(__dirname, '..', 'assets');
    if (!fs.existsSync(assetsDir)) {
        fs.mkdirSync(assetsDir, { recursive: true });
    }

    // Save data with proper formatting
    const outputPath = path.join(assetsDir, 'games.json');
    fs.writeFileSync(outputPath, JSON.stringify(gameData, null, 2));
    console.log(`\nGame data saved to ${outputPath}`);
}

main().catch(err => {
    console.error('Script failed:', err);
    process.exit(1);
});
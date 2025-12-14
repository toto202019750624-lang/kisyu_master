import { chromium } from 'playwright';

export interface MachineData {
    name: string;
    maker: string;
    deliveryDate: string;  // 納品日（最短納期） YYYY-MM-DD形式
    spec: string;          // 大当り確率 (例: "1/99.9")
    type: 'pachinko' | 'pachislot';
}

/**
 * Re.designサイトから機種情報をスクレイピング
 */
export async function scrapeMachines(): Promise<MachineData[]> {
    const browser = await chromium.launch({ headless: true });
    const page = await browser.newPage();
    const machines: MachineData[] = [];

    try {
        console.log('🔍 Re.designサイトにアクセス中...');

        // Re.designサイトにアクセス
        await page.goto('https://www.redesign777.tokyo/', {
            waitUntil: 'networkidle',
            timeout: 30000
        });

        console.log('📋 機種一覧を取得中...');

        // 機種リンクを取得
        // Re.designサイトの実際の構造: /Spec/PachinkoView?id=... または /Spec/PachislotView?id=...
        const machineLinks = await page.$$eval(
            'a[href*="/Spec/PachinkoView"], a[href*="/Spec/PachislotView"], a[href*="/Spec/"]',
            (links) => links.map(link => ({
                url: (link as HTMLAnchorElement).href,
                text: link.textContent?.trim().replace(/\s+/g, ' ') || ''
            }))
        );

        console.log(`見つかった機種リンク: ${machineLinks.length}件`);

        // 各機種の詳細ページにアクセス
        for (const link of machineLinks.slice(0, 50)) {  // 最大50件まで取得
            try {
                if (!link.url || !link.text) continue;

                console.log(`  📄 ${link.text} の詳細を取得中...`);

                // 詳細ページに移動
                await page.goto(link.url, {
                    waitUntil: 'networkidle',
                    timeout: 15000
                });

                // 機種名を取得
                const name = link.text || await page.textContent('h1, .machine-name, .kisyu-name').catch(() => '');

                if (!name || name.trim() === '') continue;

                // メーカー名を機種名テキストから抽出
                // 例: "ソフィア パチンコ新機種 「P桃剣鬼神 AD」" → "ソフィア"
                let maker = '不明';
                const nameParts = name.trim().split(/\s+/);
                if (nameParts.length > 0) {
                    // 最初の単語がメーカー名の可能性が高い
                    const firstWord = nameParts[0];
                    // 「パチンコ」「スロット」などでない場合はメーカー名とみなす
                    if (!firstWord.match(/パチンコ|スロット|新機種/)) {
                        maker = firstWord;
                    }
                }

                // 納品日（最短納期）を取得
                let deliveryDate = '';
                try {
                    const dateText = await page.locator('th:has-text("最短納期") + td, th:has-text("納品日") + td')
                        .first().textContent();
                    if (dateText) {
                        // "2026/03/15 " のような形式から日付を抽出
                        const trimmed = dateText.trim();
                        // YYYY/MM/DD 形式を YYYY-MM-DD に変換
                        deliveryDate = trimmed.replace(/\//g, '-');
                    }
                } catch { }

                // 大当り確率を取得
                let jackpot = '';
                try {
                    const probText = await page.locator('th:has-text("大当り確率") + td, th:has-text("大当たり確率") + td')
                        .first().textContent();
                    if (probText) {
                        // "1/99.9" のような形式を抽出
                        const match = probText.match(/1\/[\d.]+/);
                        if (match) {
                            jackpot = match[0].trim();
                        }
                    }
                } catch { }

                // 機種タイプを判定
                const firstChar = name.trim()[0];
                let type: 'pachinko' | 'pachislot' = 'pachinko';

                if (firstChar === 'S' || firstChar === 'L') {
                    type = 'pachislot';
                } else if (firstChar === 'P' || firstChar === 'e') {
                    type = 'pachinko';
                }

                machines.push({
                    name: name.trim(),
                    maker: maker.trim(),
                    deliveryDate: deliveryDate,
                    spec: jackpot,
                    type
                });

                console.log(`    ✅ ${name}: 納期=${deliveryDate}, 確率=${jackpot}`);

                // レート制限を避けるため少し待機
                await page.waitForTimeout(500);

            } catch (err) {
                console.error(`  ⚠️  ${link.text} の取得エラー:`, err);
                continue;
            }
        }

        console.log(`\n✅ ${machines.length}件の機種情報を取得しました`);

    } catch (error) {
        console.error('❌ スクレイピングエラー:', error);
        throw error;
    } finally {
        await browser.close();
    }

    return machines;
}

/**
 * スクリプト直接実行時のエントリーポイント
 */
if (require.main === module) {
    (async () => {
        try {
            const machines = await scrapeMachines();
            console.log('\n📊 取得データサンプル:');
            console.log(JSON.stringify(machines.slice(0, 3), null, 2));
            console.log(`\n合計: ${machines.length}件`);
        } catch (error) {
            console.error('実行エラー:', error);
            process.exit(1);
        }
    })();
}

import { scrapeMachines, MachineData } from './scraper';
import { supabase, generateMachineId, findMakerId, incrementCounter } from './id-generator';

interface SyncResult {
    success: number;
    skipped: number;
    errors: number;
    details: string[];
}

/**
 * スクレイピングデータをSupabaseに同期
 */
export async function syncToSupabase(machines: MachineData[]): Promise<SyncResult> {
    const result: SyncResult = {
        success: 0,
        skipped: 0,
        errors: 0,
        details: []
    };

    console.log(`\n🔄 ${machines.length}件の機種データを同期中...`);

    for (const machine of machines) {
        try {
            // メーカーIDを取得
            const makerId = await findMakerId(machine.maker);

            if (!makerId) {
                result.skipped++;
                result.details.push(`スキップ: ${machine.name} (メーカー不明: ${machine.maker})`);
                continue;
            }

            // 既存データチェック（機種名で重複確認）
            const { data: existing } = await supabase
                .from('kisyu_master')
                .select('kisyu_id')
                .eq('kisyu_name', machine.name)
                .eq('maker_id', makerId)
                .maybeSingle();

            if (existing) {
                result.skipped++;
                result.details.push(`スキップ: ${machine.name} (既に存在)`);
                continue;
            }

            // 新しい機種IDを生成
            const kisyuId = await generateMachineId(makerId, machine.type);

            // 納品日のパース（YYYY-MM-DD形式に変換）
            let deliveryDate: string | null = null;
            if (machine.deliveryDate) {
                try {
                    const dateMatch = machine.deliveryDate.match(/(\d{4})[-/年](\d{1,2})[-/月](\d{1,2})/);
                    if (dateMatch) {
                        const [, year, month, day] = dateMatch;
                        deliveryDate = `${year}-${month.padStart(2, '0')}-${day.padStart(2, '0')}`;
                    }
                } catch (err) {
                    console.warn(`日付パースエラー: ${machine.deliveryDate}`);
                }
            }

            // Supabaseに挿入
            const { error: insertError } = await supabase
                .from('kisyu_master')
                .insert({
                    kisyu_id: kisyuId,
                    kisyu_name: machine.name,
                    maker_id: makerId,
                    delivery_date: deliveryDate,
                    spec: machine.spec || ''
                });

            if (insertError) {
                result.errors++;
                result.details.push(`エラー: ${machine.name} - ${insertError.message}`);
                continue;
            }

            // カウンター更新
            await incrementCounter(makerId, machine.type);

            result.success++;
            result.details.push(`✅ 追加: ${machine.name} (${kisyuId})`);

        } catch (error: any) {
            result.errors++;
            result.details.push(`エラー: ${machine.name} - ${error.message}`);
        }
    }

    return result;
}

/**
 * メインエントリーポイント
 */
async function main() {
    console.log('🚀 機種マスタ自動更新を開始します...\n');

    try {
        // 1. スクレイピング
        const machines = await scrapeMachines();

        if (machines.length === 0) {
            console.log('⚠️  取得データが0件です。処理を終了します。');
            return;
        }

        // 2. Supabaseに同期
        const result = await syncToSupabase(machines);

        // 3. 結果サマリー
        console.log('\n' + '='.repeat(50));
        console.log('📊 同期結果サマリー');
        console.log('='.repeat(50));
        console.log(`✅ 成功: ${result.success}件`);
        console.log(`⏭️  スキップ: ${result.skipped}件`);
        console.log(`❌ エラー: ${result.errors}件`);
        console.log('='.repeat(50));

        // 詳細ログ（最大10件）
        if (result.details.length > 0) {
            console.log('\n📝 詳細ログ (最新10件):');
            result.details.slice(-10).forEach(detail => console.log(`  ${detail}`));
        }

        console.log('\n✨ 処理が完了しました！');

    } catch (error: any) {
        console.error('\n❌ 致命的エラー:', error.message);
        process.exit(1);
    }
}

// スクリプト実行
if (require.main === module) {
    main();
}


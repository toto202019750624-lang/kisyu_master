import { createClient, SupabaseClient } from '@supabase/supabase-js';
import * as dotenv from 'dotenv';

dotenv.config();

// 迺ｰ蠅・､画焚繝√ぉ繝・け
if (!process.env.SUPABASE_URL || !process.env.SUPABASE_SERVICE_KEY) {
    throw new Error('SUPABASE_URL縺ｨSUPABASE_SERVICE_KEY繧・env繝輔ぃ繧､繝ｫ縺ｫ險ｭ螳壹＠縺ｦ縺上□縺輔＞');
}

const supabase: SupabaseClient = createClient(
    process.env.SUPABASE_URL,
    process.env.SUPABASE_SERVICE_KEY
);

/**
 * 繝｡繝ｼ繧ｫ繝ｼ繝槭せ繧ｿ縺九ｉ谺｡縺ｮ讖溽ｨｮID繧堤函謌・
 */
export async function generateMachineId(
    makerId: string,
    type: 'pachinko' | 'pachislot'
): Promise<string> {
    const { data: maker, error } = await supabase
        .from('maker_master')
        .select('pachinko_counter, pachislot_counter')
        .eq('maker_id', makerId)
        .single();

    if (error || !maker) {
        throw new Error(`繝｡繝ｼ繧ｫ繝ｼ ${makerId} 縺瑚ｦ九▽縺九ｊ縺ｾ縺帙ｓ: ${error?.message}`);
    }

    const counter = type === 'pachinko'
        ? maker.pachinko_counter + 1
        : maker.pachislot_counter + 1;

    // 繝｡繝ｼ繧ｫ繝ｼ逡ｪ蜿ｷ繝槭ャ繝斐Φ繧ｰ・・AKER_NUMBERS.md縺九ｉ・・
    const makerNumbers: Record<string, string> = {
        'SOPHIA': '0001',
        'SHICHISHO': '0002',
        'FUJISHOJI': '0003',
        'KYORAKU': '0004',
        'SANSEI': '0005',
        'NEWGIN': '0006',
        'DAIICHI': '0007',
        'MESSY': '0008',
        'JB': '0009',
        'TAKEUYA': '0010',
        'GINZA': '0011',
        'SANYO': '0012',
        'HEIWA': '0013',
        'SAMMY': '0014',
        'ELECO': '0015',
        'AMTEX': '0016',
        'TAIYO': '0017'
    };

    const makerNumber = makerNumbers[makerId] || '9999';
    const prefix = type === 'pachinko' ? 'P' : 'S';
    const machineNumber = counter.toString().padStart(5, '0');

    return `${prefix}${makerNumber}${machineNumber}`;
}

/**
 * 繝｡繝ｼ繧ｫ繝ｼ蜷阪°繧峨Γ繝ｼ繧ｫ繝ｼID繧貞叙蠕暦ｼ医≠縺・∪縺・､懃ｴ｢・・
 */
export async function findMakerId(makerName: string): Promise<string | null> {
    const { data: makers, error } = await supabase
        .from('maker_master')
        .select('maker_id, maker_name');

    if (error || !makers) {
        console.error('繝｡繝ｼ繧ｫ繝ｼ讀懃ｴ｢繧ｨ繝ｩ繝ｼ:', error);
        return null;
    }

    // 螳悟・荳閾ｴ繧貞━蜈・
    const exactMatch = makers.find(m => m.maker_name === makerName);
    if (exactMatch) return exactMatch.maker_id;

    // 驛ｨ蛻・ｸ閾ｴ
    const partialMatch = makers.find(m =>
        m.maker_name.includes(makerName) || makerName.includes(m.maker_name)
    );
    if (partialMatch) return partialMatch.maker_id;

    console.warn(`笞・・ 繝｡繝ｼ繧ｫ繝ｼ "${makerName}" 縺後・繧ｹ繧ｿ縺ｫ隕九▽縺九ｊ縺ｾ縺帙ｓ`);
    return null;
}

/**
 * 繧ｫ繧ｦ繝ｳ繧ｿ繝ｼ繧呈峩譁ｰ
 */
export async function incrementCounter(
    makerId: string,
    type: 'pachinko' | 'pachislot'
): Promise<void> {
    const column = type === 'pachinko' ? 'pachinko_counter' : 'pachislot_counter';

    // 迴ｾ蝨ｨ縺ｮ蛟､繧貞叙蠕・
    const { data: maker } = await supabase
        .from('maker_master')
        .select(column)
        .eq('maker_id', makerId)
        .single();

    if (maker) {
        // +1縺励※譖ｴ譁ｰ
        const newValue = ((maker as any)[column] || 0) + 1;
        const { error } = await supabase
            .from('maker_master')
            .update({ [column]: newValue })
            .eq('maker_id', makerId);

        if (error) {
            console.error('繧ｫ繧ｦ繝ｳ繧ｿ繝ｼ譖ｴ譁ｰ繧ｨ繝ｩ繝ｼ:', error);
        }
    }
}

export { supabase };

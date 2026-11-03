// Word lists the local parser understands (English, Indonesian, Malay).
// All lower case; matching is case-insensitive.

import '../entities/expense.dart';

/// ISO weekday → names.
const weekdayNames = <int, List<String>>{
  1: ['monday', 'mon', 'senin', 'isnin'],
  2: ['tuesday', 'tue', 'tues', 'selasa'],
  3: ['wednesday', 'wed', 'rabu'],
  4: ['thursday', 'thu', 'thur', 'thurs', 'kamis', 'khamis'],
  5: ['friday', 'fri', 'jumat', "jum'at", 'jumaat'],
  6: ['saturday', 'sat', 'sabtu'],
  7: ['sunday', 'sun', 'minggu', 'ahad'],
};

/// Month number → names (EN / ID / MS, full and short).
const monthNames = <int, List<String>>{
  1: ['january', 'jan', 'januari'],
  2: ['february', 'feb', 'februari', 'pebruari'],
  3: ['march', 'mar', 'maret', 'mac'],
  4: ['april', 'apr'],
  5: ['may', 'mei'],
  6: ['june', 'jun', 'juni'],
  7: ['july', 'jul', 'juli', 'julai'],
  8: ['august', 'aug', 'agustus', 'agu', 'agt', 'ags', 'ogos', 'ogo'],
  9: ['september', 'sep', 'sept'],
  10: ['october', 'oct', 'oktober', 'okt'],
  11: ['november', 'nov', 'nop'],
  12: ['december', 'dec', 'desember', 'des', 'disember', 'dis'],
};

/// Relative day words → offset from today.
const relativeDays = <String, int>{
  'today': 0,
  'tonight': 0,
  'hari ini': 0,
  'hari ni': 0,
  'malam ini': 0,
  'malam ni': 0,
  'malem ini': 0,
  'malem ni': 0,
  'tomorrow': 1,
  'tmr': 1,
  'tmrw': 1,
  'besok': 1,
  'besuk': 1,
  'bsk': 1,
  'bsok': 1,
  'esok': 1,
  'lusa': 2,
  'day after tomorrow': 2,
  'the day after tomorrow': 2,
  'yesterday': -1,
  'kemarin': -1,
  'kemaren': -1,
  'kmrn': -1,
  'semalam': -1,
};

/// Words that push a weekday into next week ("next friday", "jumat depan").
const nextPrefixes = ['next'];
const nextSuffixes = ['depan', 'minggu depan', 'next week', 'minggu hadapan'];

/// "next week" on its own → Monday of next week.
const nextWeekPhrases = ['next week', 'minggu depan', 'minggu hadapan'];

/// Time-of-day words.
const morningWords = ['pagi', 'morning', 'in the morning'];
const middayWords = ['siang', 'tengah hari', 'noon'];
const afternoonWords = ['sore', 'petang', 'afternoon', 'in the afternoon'];
const nightWords = [
  'malam',
  'malem',
  'night',
  'tonight',
  'evening',
  'in the evening',
];

/// Words that introduce a time ("jam 2", "pukul 9").
const timeLead = ['jam', 'pukul', 'pkl', 'pk', 'at', '@'];

/// Range separators between two times / hours.
const rangeSeparators = [
  '-',
  '–',
  'to',
  'till',
  'until',
  'sampai',
  'sampe',
  'hingga',
  'sd',
  's/d',
  'smp',
];

/// Words that mean a time is when something ends ("sampe 9", "until 5pm").
const untilWords = [
  'sampe',
  'sampai',
  'hingga',
  'sehingga',
  's/d',
  'until',
  'till',
  'to',
];

const hourUnits = ['jam', 'hours', 'hour', 'hrs', 'hr', 'h', 'j'];
const minuteUnits = ['menit', 'minit', 'minutes', 'minute', 'mins', 'min', 'm'];

/// Words dropped from the start/end of a title.
const titleFillers = {
  'ada',
  'jam',
  'pukul',
  'pkl',
  'pada',
  'on',
  'at',
  'di',
  '@',
  'hari',
  'by',
  'before',
  'sebelum',
  'tanggal',
  'tgl',
  'selama',
  'for',
  'this',
  'ini',
  'the',
  'dan',
  'and',
};

// ---- type cues ----

const classWords = ['kelas', 'class', 'kuliah', 'lecture', 'kuliyah'];
const extraWords = [
  'pengganti',
  'replacement',
  'ganti',
  'gantian',
  'tambahan',
  'make-up',
  'makeup',
  'make up',
  'extra',
];
const cancelWords = [
  'batal',
  'dibatalkan',
  'cancel',
  'cancelled',
  'canceled',
  'libur',
  'diliburkan',
  'off',
  'tiada kelas',
  'takde kelas',
  'no class',
  'ga ada kelas',
  'gak ada kelas',
  'nggak ada kelas',
  'ngga ada kelas',
  'ga jadi',
  'gak jadi',
  'nggak jadi',
  'ngga jadi',
];
const taskWords = [
  'kumpul',
  'kumpulin',
  'mengumpulkan',
  'submit',
  'deadline',
  'due',
  'tenggat',
  'hantar',
  'serahkan',
  'kerjakan',
  'kerjain',
  'ngerjain',
  'ngumpulin',
  'selesaikan',
  'selesain',
  'kelarin',
  'beresin',
  'siapkan',
  'tugas',
  'nugas',
  'revisi',
  'pr',
  'assignment',
  'homework',
  'finish',
  'todo',
  'to do',
  'to-do',
  'ingetin',
  'ingatkan',
  'remind me',
];

/// Starting a line with one of these means it is still to be done: never
/// money already spent, whatever amount it mentions.
const intentWords = [
  'mau',
  'pengen',
  'pengin',
  'pingin',
  'ingin',
  'pgn',
  'harus',
  'kudu',
  'mesti',
  'perlu',
  'nak',
  'need to',
  'have to',
  'gotta',
  'wanna',
  'want to',
];
const notePrefixes = [
  'ide',
  'idea',
  'note',
  'notes',
  'catat',
  'catatan',
  'nota',
];
const somedayWords = [
  'nanti',
  'nantinya',
  'someday',
  'some day',
  'one day',
  'kapan-kapan',
  'kapan kapan',
  'kapan2',
  'suatu saat',
  'suatu hari',
  'lain kali',
  'satu hari nanti',
];

/// A wish to buy: the text becomes a Thing, a money amount its price.
const thingWishWords = [
  'pengen beli',
  'pengin beli',
  'ingin beli',
  'mau beli',
  'pgn beli',
  'pingin beli',
  'wishlist',
  'want to buy',
  'wanna buy',
  'nak beli',
];

/// A wish to try something: the text becomes an Activity.
const tryWishWords = [
  'pengen coba',
  'pengin coba',
  'ingin coba',
  'mau coba',
  'pgn coba',
  'pingin coba',
  'want to try',
  'wanna try',
  'nak cuba',
  'nak coba',
];

// ---- money ----

/// Category keywords, checked in this order (more specific first).
const categoryWords = <ExpenseCategory, List<String>>{
  ExpenseCategory.food: [
    'makan',
    'makanan',
    'makan siang',
    'makan malam',
    'sarapan',
    'kopi',
    'coffee',
    'latte',
    'teh',
    'tea',
    'minum',
    'minuman',
    'drink',
    'drinks',
    'lunch',
    'dinner',
    'breakfast',
    'brunch',
    'snack',
    'snacks',
    'jajan',
    'boba',
    'nasi',
    'mee',
    'mie',
    'roti',
    'ayam',
    'bakso',
    'mamak',
    'tapau',
    'ngopi',
    'nongkrong',
    'kantin',
    'warteg',
    'warung',
    'nasgor',
    'indomie',
    'martabak',
    'gorengan',
    'es teh',
    'thai tea',
    'food',
    'meal',
    'kfc',
    'mcd',
    'mcdonalds',
    'starbucks',
    'grabfood',
    'gofood',
    'foodpanda',
    'cafe',
    'kafe',
    'groceries',
    'grocery',
  ],
  ExpenseCategory.transport: [
    'grab',
    'gojek',
    'gocar',
    'goride',
    'grabbike',
    'grabcar',
    'pertalite',
    'ongkir',
    'ojek',
    'ojol',
    'taxi',
    'taksi',
    'uber',
    'bus',
    'bas',
    'train',
    'kereta',
    'krl',
    'lrt',
    'mrt',
    'ktm',
    'bensin',
    'petrol',
    'fuel',
    'minyak',
    'parking',
    'parkir',
    'toll',
    'tol',
    'touch n go',
    'tng',
    'transport',
    'flight',
  ],
  ExpenseCategory.bills: [
    'bill',
    'bills',
    'tagihan',
    'listrik',
    'electricity',
    'wifi',
    'internet',
    'pulsa',
    'kuota',
    'paket data',
    'token listrik',
    'topup',
    'top up',
    'reload',
    'rent',
    'sewa',
    'kos',
    'kost',
    'phone',
    'langganan',
    'subscription',
    'netflix',
    'spotify',
    'yuran',
    'fee',
    'fees',
    'laundry',
    'dobi',
  ],
  ExpenseCategory.shopping: [
    'beli',
    'belanja',
    'shopping',
    'shopee',
    'lazada',
    'tokopedia',
    'buy',
    'bought',
    'baju',
    'shirt',
    'shoes',
    'sepatu',
    'kasut',
    'book',
    'buku',
    'stationery',
    'alat tulis',
  ],
};

/// Spend words that are not tied to a category.
const genericSpendWords = [
  'bayar',
  'membayar',
  'pay',
  'paid',
  'spent',
  'spend',
  'harga',
  'habis',
  'abis',
  'expense',
  'belanja',
];

/// Money coming in. A spend word in the same line wins ("uang jajan habis
/// 20rb" is spending).
const incomeWords = [
  'dpt uang',
  'dapat uang',
  'dapet uang',
  'dpt duit',
  'dapat duit',
  'dapet duit',
  'dpt gaji',
  'dapat gaji',
  'dapet gaji',
  'terima uang',
  'terima duit',
  'dikasih uang',
  'dikasi uang',
  'dikirim uang',
  'uang jajan',
  'uang saku',
  'uang bulanan',
  'duit jajan',
  'gaji',
  'gajian',
  'beasiswa',
  'pemasukan',
  'transferan',
  'income',
  'salary',
  'allowance',
  'scholarship',
  'got paid',
  'received',
  'refund',
];

/// Verbs dropped from the start of an income's title ("dpt uang jajan" is
/// saved as "uang jajan").
const incomeVerbs = [
  'dpt',
  'dapat',
  'dapet',
  'terima',
  'nerima',
  'dikasih',
  'dikasi',
  'dikirim',
  'got',
];

// Creates or refreshes the pilot demo accounts in Supabase Auth and profiles.
//
// Usage (Git Bash / Linux / macOS):
//   SUPABASE_URL="https://<ref>.supabase.co" \
//   SUPABASE_SERVICE_ROLE_KEY="<service-role-key>" \
//   npm run seed:demo
//
// The service role key is a secret. Never commit it or use it in a client app.
// This script is idempotent: re-running it resets the demo passwords and profile
// roles, so do NOT run it against a production project.

const url = (process.env.SUPABASE_URL ?? '').replace(/\/+$/, '');
const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY ?? '';

if (!url || !serviceKey) {
  console.error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY.');
  console.error('Set both environment variables, then run: npm run seed:demo');
  process.exit(1);
}

const DEMO_PASSWORD = 'Admin@1234';
const accounts = [
  {
    label: 'Web admin (admin)',
    email: 'admin@efp.local',
    password: DEMO_PASSWORD,
    role: 'admin',
    full_name: 'System Administrator',
    phone: '+251911000001',
    police_id: null,
    preferred_language: 'en',
  },
  {
    label: 'Web admin (office staff)',
    email: 'office@efp.local',
    password: 'Office@1234',
    role: 'office_staff',
    full_name: 'Office Staff',
    phone: '+251911000003',
    police_id: null,
    preferred_language: 'en',
  },
  {
    label: 'Police app officer 1 (Police ID FP-001)',
    email: 'fp001@officer.efp.local',
    password: 'Officer@1234',
    role: 'officer',
    full_name: 'Officer Abebe',
    phone: '+251911000002',
    police_id: 'FP-001',
    preferred_language: 'en',
  },
  {
    label: 'Police app officer 2 (Police ID FP-002)',
    email: 'fp002@officer.efp.local',
    password: 'Officer@1234',
    role: 'officer',
    full_name: 'Officer Hanna',
    phone: '+251911000004',
    police_id: 'FP-002',
    preferred_language: 'en',
  },
  {
    label: 'Citizen app 1 (driver Abebe Kebede, seeded licence AA-100001)',
    email: '0911000101@citizen.efp.local',
    password: 'Citizen@1234',
    role: 'citizen',
    full_name: 'Abebe Kebede',
    phone: '+251911000101',
    police_id: null,
    preferred_language: 'en',
  },
  {
    label: 'Citizen app 2 (driver Hanna Tesfaye, seeded licence AA-100002)',
    email: '0911000102@citizen.efp.local',
    password: 'Citizen@1234',
    role: 'citizen',
    full_name: 'Hanna Tesfaye',
    phone: '+251911000102',
    police_id: null,
    preferred_language: 'am',
  },
];

async function call(method, path, { body, headers = {}, allow = [] } = {}) {
  const response = await fetch(`${url}${path}`, {
    method,
    headers: {
      apikey: serviceKey,
      Authorization: `Bearer ${serviceKey}`,
      'Content-Type': 'application/json',
      ...headers,
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await response.text();
  let data = null;
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = text;
    }
  }
  if (!response.ok && !allow.includes(response.status)) {
    throw new Error(`${method} ${path} failed with HTTP ${response.status}: ${text}`);
  }
  return { status: response.status, data };
}

async function listAllUsers() {
  const users = [];
  let page = 1;
  for (;;) {
    const { data } = await call('GET', `/auth/v1/admin/users?page=${page}&per_page=1000`);
    const batch = Array.isArray(data?.users) ? data.users : [];
    users.push(...batch);
    if (batch.length < 1000) break;
    page += 1;
  }
  return users;
}

async function run() {
  const existing = await listAllUsers();
  const byEmail = new Map(existing.map((user) => [String(user.email ?? '').toLowerCase(), user]));

  console.log(`Supabase project: ${url}`);
  console.log(`Existing auth users: ${existing.length}`);

  for (const account of accounts) {
    const email = account.email.toLowerCase();
    let user = byEmail.get(email);

    if (!user) {
      const { data } = await call('POST', '/auth/v1/admin/users', {
        body: {
          email,
          password: account.password,
          email_confirm: true,
          user_metadata: {
            full_name: account.full_name,
            phone: account.phone,
            preferred_language: account.preferred_language,
          },
        },
      });
      user = data?.user ?? data;
      if (!user?.id) throw new Error(`Could not create auth user for ${email}`);
      console.log(`+ created ${email}`);
    } else {
      // Keep the demo credentials predictable when the script is re-run.
      await call('PUT', `/auth/v1/admin/users/${user.id}`, {
        body: { password: account.password, email_confirm: true },
      });
      console.log(`= updated password ${email}`);
    }

    await call('POST', '/rest/v1/profiles?on_conflict=id', {
      headers: { Prefer: 'resolution=merge-duplicates,return=representation' },
      body: {
        id: user.id,
        role: account.role,
        full_name: account.full_name,
        phone: account.phone,
        police_id: account.police_id,
        preferred_language: account.preferred_language,
        is_active: true,
      },
    });
  }

  console.log('\nDemo accounts are ready. Sign in with:\n');
  console.log('WEB ADMIN (email + password)');
  console.log('  Admin:        admin@efp.local / Admin@1234');
  console.log('  Office staff: office@efp.local / Office@1234');
  console.log('\nPOLICE APP (Police ID + password)');
  console.log('  FP-001 / Officer@1234');
  console.log('  FP-002 / Officer@1234');
  console.log('\nCITIZEN APP (phone + password, or use Register)');
  console.log('  0911000101 / Citizen@1234  (Abebe Kebede, demo driver AA-100001)');
  console.log('  0911000102 / Citizen@1234  (Hanna Tesfaye, demo driver AA-100002)');
  console.log('\nOther demo drivers from the seed: OR-200003 / Dawit Mekonnen / +251911000103.');
  console.log('Change every password before any real pilot. Demo passwords are public.');
}

run().catch((error) => {
  console.error(error.message ?? error);
  process.exit(1);
});

'use client';

import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { ShieldCheck } from 'lucide-react';

export default function HomePage() {
  const router = useRouter();
  useEffect(() => {
    router.replace('/login/');
  }, [router]);
  return (
    <div className="flex min-h-screen items-center justify-center bg-navy-950 text-white">
      <div className="flex items-center gap-3 text-sm text-navy-100">
        <ShieldCheck className="h-5 w-5 text-gold-400" />
        EFP Traffic
      </div>
    </div>
  );
}

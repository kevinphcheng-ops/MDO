'use client';

import { useEffect, useState } from 'react';
import axios from 'axios';

interface HealthStatus {
  status: string;
  timestamp: string;
  uptime: number;
}

export default function Home() {
  const [health, setHealth] = useState<HealthStatus | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    axios
      .get<HealthStatus>('/api/health')
      .then((res) => setHealth(res.data))
      .catch((err) => setError(err.message));
  }, []);

  return (
    <main className="flex min-h-screen flex-col items-center justify-center p-8">
      <h1 className="text-4xl font-bold mb-8">LIMO Platform</h1>

      <div className="rounded-lg border p-6 max-w-md w-full">
        <h2 className="text-xl font-semibold mb-4">Backend Health Check</h2>
        {error && (
          <p className="text-red-600">
            Connection failed: {error}
          </p>
        )}
        {health && (
          <div className="space-y-2 text-sm">
            <p>
              Status: <span className="font-mono text-green-600">{health.status}</span>
            </p>
            <p>
              Timestamp: <span className="font-mono">{health.timestamp}</span>
            </p>
            <p>
              Uptime: <span className="font-mono">{Math.round(health.uptime)}s</span>
            </p>
          </div>
        )}
        {!health && !error && <p className="text-neutral-500">Connecting...</p>}
      </div>
    </main>
  );
}

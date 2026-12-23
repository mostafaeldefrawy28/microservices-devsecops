import { render, screen, waitFor } from '@testing-library/react';
import '@testing-library/jest-dom/vitest';
import { expect, test, vi } from 'vitest';
import axios from 'axios';
import App from './App';

vi.mock('axios', () => ({ default: { get: vi.fn().mockResolvedValue({ data: [] }) } }));

test('renders task manager header and fetches tasks', async () => {
  render(<App />);
  expect(screen.getByText(/Task Manager/i)).toBeInTheDocument();
  const apiUrl = import.meta.env.VITE_API_URL || '/api';
  await waitFor(() => expect(axios.get).toHaveBeenCalledWith(`${apiUrl}/tasks`));
});

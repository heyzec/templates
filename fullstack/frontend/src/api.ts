export type Item = { id: number; name: string };

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`/api${path}`, {
    ...init,
    headers: { "Content-Type": "application/json", ...init?.headers },
  });
  if (!res.ok) throw new Error(`${res.status} ${res.statusText}`);
  return res.json() as Promise<T>;
}

export const listItems = () => request<Item[]>("/items");

export const createItem = (name: string) =>
  request<Item>("/items", { method: "POST", body: JSON.stringify({ name }) });

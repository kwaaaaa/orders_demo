const API_URL = import.meta.env.VITE_API_URL || "http://localhost:3000"

async function request(path, options = {}) {
  const response = await fetch(`${API_URL}${path}`, {
    headers: { "Content-Type": "application/json", Accept: "application/json" },
    ...options
  })

  if (!response.ok) {
    const body = await response.json().catch(() => ({}))
    throw new Error(body.error || `Request failed: ${response.status}`)
  }

  return response.json()
}

export const fetchUsers = () => request("/api/users")
export const fetchUser = (id) => request(`/api/users/${id}`)
export const transitionOrder = (orderId, to) =>
  request(`/api/orders/${orderId}/transition`, {
    method: "POST",
    body: JSON.stringify({ to })
  })

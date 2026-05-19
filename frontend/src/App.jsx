import { useCallback, useEffect, useState } from "react"
import { fetchUser, fetchUsers, transitionOrder } from "./api"

function statusClass(status) {
  return `status status-${status}`
}

export default function App() {
  const [users, setUsers] = useState([])
  const [selectedId, setSelectedId] = useState(null)
  const [detail, setDetail] = useState(null)
  const [listLoading, setListLoading] = useState(true)
  const [detailLoading, setDetailLoading] = useState(false)
  const [error, setError] = useState(null)
  const [pending, setPending] = useState({})

  const loadUsers = useCallback(async () => {
    const data = await fetchUsers()
    setUsers(data)
    return data
  }, [])

  const loadDetail = useCallback(async (id) => {
    setDetailLoading(true)
    setError(null)
    try {
      const data = await fetchUser(id)
      setDetail(data)
      return data
    } catch (e) {
      setError(e.message)
    } finally {
      setDetailLoading(false)
    }
  }, [])

  useEffect(() => {
    loadUsers().catch((e) => setError(e.message)).finally(() => setListLoading(false))
  }, [loadUsers])

  useEffect(() => {
    if (selectedId) {
      setDetail(null)
      loadDetail(selectedId)
    } else {
      setDetail(null)
    }
  }, [selectedId, loadDetail])

  const handleTransition = async (orderId, to) => {
    setPending((p) => ({ ...p, [orderId]: true }))
    setError(null)

    try {
      const data = await transitionOrder(orderId, to)

      setDetail(data)

      await loadUsers()
    } catch (e) {
      setError(e.message)
    } finally {
      setPending((p) => ({ ...p, [orderId]: false }))
    }
  }

  if (!selectedId) {
    return (
      <div>
        <h1>Пользователи</h1>
        {listLoading && <p className="loading">Загрузка...</p>}
        {error && <p className="error">{error}</p>}
        <ul className="user-list">
          {users.map((u) => (
            <li key={u.id}>
              <button type="button" onClick={() => setSelectedId(u.id)}>
                {u.name} — баланс: {u.balance.toFixed(2)} ₽
              </button>
            </li>
          ))}
        </ul>
      </div>
    )
  }

  return (
    <div>
      <button type="button" className="back" onClick={() => setSelectedId(null)}>
        ← Назад к списку
      </button>
      {detailLoading && !detail && <p className="loading">Загрузка...</p>}
      {detail && (
        <>
          <h1>{detail.name}</h1>
          <p className="balance">
            Баланс: <strong>{detail.balance.toFixed(2)} ₽</strong>
          </p>
          <div className="orders">
            {detail.orders.map((order) => (
              <article
                key={order.id}
                className={`order-card${pending[order.id] ? " order-card--pending" : ""}`}
              >
                <header>
                  <strong>Заказ #{order.id}</strong>
                  <span className={statusClass(order.status)}>{order.status}</span>
                </header>
                <p>{order.description}</p>
                <p>Сумма: {order.amount.toFixed(2)} ₽</p>
                {order.allowed_transitions.length > 0 && (
                  <div className="actions">
                    {order.allowed_transitions.map((to) => (
                      <button
                        key={to}
                        type="button"
                        disabled={pending[order.id]}
                        onClick={() => handleTransition(order.id, to)}
                      >
                        {pending[order.id] ? "…" : `→ ${to}`}
                      </button>
                    ))}
                  </div>
                )}
              </article>
            ))}
          </div>
        </>
      )}
      {error && <p className="error">{error}</p>}
    </div>
  )
}

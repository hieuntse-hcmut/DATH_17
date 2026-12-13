import { Navigate } from 'react-router'
import { useMe } from '~/services/me.query'
import MainLayout from './Main.layout'

export default function AdminLayout() {
    const { data: me, isLoading } = useMe()
    if (isLoading) return null
    return me?.role === 'ADMIN' ? <MainLayout /> : <Navigate to="/" replace />
}

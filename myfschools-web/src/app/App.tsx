import { BrowserRouter } from 'react-router-dom'
import { AuthProvider } from '../core/auth/auth-context'
import { AppRouter } from './routes/AppRouter'
import './styles.css'

export function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <AppRouter />
      </AuthProvider>
    </BrowserRouter>
  )
}

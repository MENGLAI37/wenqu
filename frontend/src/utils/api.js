import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  timeout: 60000
})

export async function askQuestion(question) {
  const response = await api.post('/ask', { question })
  return response.data
}

export async function getSuggestions() {
  const response = await api.get('/suggestions')
  return response.data.suggestions
}

export async function getHealth() {
  const response = await api.get('/health')
  return response.data
}

export async function getSchema() {
  const response = await api.get('/schema')
  return response.data.schema
}
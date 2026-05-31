import express from 'express';
import cors from 'cors';
import { saveTodo, getTodos, deleteTodo } from './src/controllers/todo';

const app = express();
const port = process.env.PORT || 3000;
app.use(cors()); 
app.use(express.json());
app.post('/api/todos', saveTodo);
app.get('/api/todos', getTodos);
app.delete('/api/todos/:uuid', deleteTodo);
app.listen(port, () => {
  console.log(`🚀 Server listening on port ${port}`);
});
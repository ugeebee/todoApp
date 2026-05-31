import { Request, Response } from 'express';
import db from '../config/db';

export const saveTodo = async (req: Request, res: Response) => {
  const { uuid, title, description, iscompleted } = req.body;
  if (!uuid || !title) {
    return res.status(400).json({ error: "UUID and title are required." });
  }
  const completedState = iscompleted ? 1 : 0;

  const query = `
    INSERT INTO todos (uuid, title, description, is_completed) 
    VALUES (?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE 
      title = VALUES(title), 
      description = VALUES(description), 
      is_completed = VALUES(is_completed);
  `;

  try {
    await db.execute(query, [uuid, title, description, completedState]);
    res.status(200).json({ 
      message: "Task saved", 
      data: { uuid, title, description, iscompleted } 
    });
  } catch (error) {
    console.error("Database error:", error);
    res.status(500).json({ error: "Failed to save task" });
  }
};

export const getTodos = async (req: Request, res: Response) => {
  try {
    const [rows] = await db.query('SELECT * FROM todos');
    res.status(200).json(rows);
  } catch (error) {
    console.error("Database error:", error);
    res.status(500).json({ error: "Failed to fetch tasks" });
  }
};

export const deleteTodo = async (req: Request, res: Response) => {
  const { uuid } = req.params; 
  try {
    await db.execute('DELETE FROM todos WHERE uuid = ?', [uuid]);
    res.status(200).json({ message: "Task deleted successfully" });
  } catch (error) {
    console.error("Database error:", error);
    res.status(500).json({ error: "Failed to delete task" });
  }
};
/** How long a removed exercise can be brought back, as in a workout in progress. */
export const UNDO_MS = 7_500;

/**
 * Exercises taken off the page that the server has not been told about yet: each waits for its
 * Undo, and goes at once when the page is left.
 */
export class HeldRemovals {
  private readonly waiting = new Map<string, ReturnType<typeof setTimeout>>();

  constructor(private readonly send: (key: string) => void) {}

  hold(key: string): void {
    this.takeBack(key);
    this.waiting.set(
      key,
      setTimeout(() => this.settle(key), UNDO_MS),
    );
  }

  /** Whether it was still waiting. */
  takeBack(key: string): boolean {
    clearTimeout(this.waiting.get(key));
    return this.waiting.delete(key);
  }

  /** Sends everything that waits. */
  flush(): void {
    [...this.waiting.keys()].forEach((key) => this.settle(key));
  }

  private settle(key: string): void {
    if (this.takeBack(key)) this.send(key);
  }
}

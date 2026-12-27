import type { LucideIcon } from 'lucide-react';
import type { ReactNode } from 'react';
import type { Capability } from '../api/types';
import type { AnyIcon } from '../ui/drawnIcon';

/**
 * The seam between this web and what only the hosted one has. The web knows this type and the one
 * file that fills it, `src/hosted/index.tsx`; in a copy without the hosted part the file is there
 * too and fills it with nothing.
 */
export interface HostedWeb {
  /** What to say about an app the owner of the server has checked, by the key the API gives it. */
  verifiedApp(key: string): VerifiedAppWords | null;
  /** Pages of its own inside the portal. */
  pages: readonly HostedPage[];
  /** The page that says what an account has, for a server that decides it account by account. */
  accountPage: AccountPage | null;
  /**
   * What to say about a capability of the account on such a server, where it is used: that it is
   * withheld, in place of the web's own sentence, or what else there is to know about it.
   */
  capabilityNote(capability: Capability): CapabilityWords | null;
}

export interface VerifiedAppWords {
  name: string;
  /** Its website, where its name leads. */
  url: string;
  /** All that it sees, one thing a line. */
  sees: readonly string[];
  /** The same in a few words, for the list of connected apps. */
  seesShort: string;
}

export interface HostedPage {
  /** From the root, such as `/page`. */
  path: `/${string}`;
  element: ReactNode;
  /** Its item under Connect, and its row in a phone's profile; without it nothing leads there. */
  menu?: PageMenu;
}

export interface PageMenu {
  label: string;
  /** What is on it, for the row. */
  hint: string;
  icon: AnyIcon;
  /** Other words the command palette finds it by. */
  keywords: string;
}

export interface AccountPage {
  to: string;
  title: string;
  /** What is on it, for the row that leads there. */
  hint: string;
  icon: LucideIcon;
  /** Other words the command palette finds it by. */
  keywords: string;
}

export interface CapabilityWords {
  text: string;
  /** Where there is more about it. */
  link: { to: string; label: string };
}

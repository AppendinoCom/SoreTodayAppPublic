import { Clock, Lock } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { CapabilityName } from '../api/types';
import { hostedWeb } from '../hosted';
import { NoticeLine } from '../ui/NoticeLine';
import { withheldText } from './capabilityText';
import { capabilityOf, useCapabilities } from './useInstance';

/**
 * What there is to know about a capability where it is used: that the server withholds it from
 * this account, or what the hosted server says about it. Nothing on a server where every account
 * has everything.
 */
export function CapabilityNote({
  name,
  className,
}: {
  name: CapabilityName;
  className?: string | undefined;
}) {
  const answer = useCapabilities().data;
  const capability = capabilityOf(answer, name);
  if (!answer || !capability) return null;
  const words = answer.mode === 'managed' ? hostedWeb.capabilityNote(capability) : null;
  if (!words && capability.granted) return null;
  return (
    <NoticeLine
      icon={capability.granted ? Clock : Lock}
      className={className}
      actions={
        words && (
          <Link to={words.link.to} className="btn btn-secondary btn-sm">
            {words.link.label}
          </Link>
        )
      }
    >
      {words?.text ?? withheldText(name)}
    </NoticeLine>
  );
}

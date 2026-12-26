import { useQuery } from '@tanstack/react-query';
import type { OpenApiDocument } from './openapi';
import { t } from '../../../text/text';

/** Where this site has the document of the API (`scripts/openapi.ts`). */
export const OPENAPI_URL = '/openapi.json';

/** The OpenAPI document; a big file, so it is read only once the reference is open. */
export function useApiDocument() {
  return useQuery({
    queryKey: ['openapi'],
    staleTime: Infinity,
    queryFn: async () => {
      const answer = await fetch(OPENAPI_URL);
      if (!answer.ok) throw new Error(t('The API reference could not be loaded.'));
      return (await answer.json()) as OpenApiDocument;
    },
  });
}

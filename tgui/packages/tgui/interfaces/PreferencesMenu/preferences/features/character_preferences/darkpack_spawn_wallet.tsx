// THIS IS A DARKPACK FILE
import { CheckboxInput, type FeatureToggle } from '../base';

export const spawn_without_wallet: FeatureToggle = {
  name: 'Без бумажника',
  description:
    'Персонаж появится без бумажника. Рабочие вещи, которые лежали бы в нём, по возможности сразу окажутся на персонаже.',
  component: CheckboxInput,
};
